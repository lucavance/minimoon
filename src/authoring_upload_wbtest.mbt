///|
test "upload_file emits typed progress and completion host effects" {
  let completed : Ref[Result[UploadFileResult, HostError]?] = Ref(None)
  let progress : Ref[Result[UploadProgress, HostError]?] = Ref(None)
  let command = upload_file(
    UploadFileRequest::new(
      "https://upload.example.test/file",
      "/tmp/minimoon.png",
      field_name="asset",
      form_data={ "folder": "drafts" },
      headers={ "x-token": "test" },
    ),
    Emit(value => {
      completed.val = Some(value)
      none
    }),
    on_progress=Emit(value => {
      progress.val = Some(value)
      none
    }),
  )
  match command.0 {
    @val.CmdHostEffectWithProgress(capability, payload, resolve, on_progress) => {
      assert_eq(capability, "wx.uploadFile")
      assert_true(payload.contains("upload.example.test"))
      let _ = on_progress(
        @val.HostProgress(
          "{\"totalBytesSent\":2,\"totalBytesExpectedToSend\":3,\"progress\":67}",
        ),
      )
      match progress.val {
        Some(Ok(value)) => {
          assert_eq(value.loaded, 2)
          assert_eq(value.total, 3)
          assert_eq(value.percent, 67)
        }
        _ => fail("upload progress was not decoded")
      }
      let _ = resolve(@val.HostOk("{\"statusCode\":201,\"data\":\"ok\"}"))
      match completed.val {
        Some(Ok(value)) => {
          assert_eq(value.status_code, 201)
          assert_eq(value.data, "ok")
        }
        _ => fail("upload result was not decoded")
      }
    }
    _ => fail("upload_file must emit a progress-aware host effect")
  }
}

///|
test "upload_file rejects malformed progress payloads" {
  let received : Ref[Result[UploadProgress, HostError]?] = Ref(None)
  let command = upload_file(
    UploadFileRequest::new("https://upload.example.test/file", "/tmp/x"),
    Emit(_ => none),
    on_progress=Emit(value => {
      received.val = Some(value)
      none
    }),
  )
  match command.0 {
    @val.CmdHostEffectWithProgress(_, _, _, on_progress) =>
      for
        raw in [
          "{", "[]", "{\"loaded\":3}", "{\"loaded\":-1,\"total\":10}", "{\"loaded\":0,\"total\":0}",
          "{\"loaded\":11,\"total\":10}", "{\"totalBytesSent\":1,\"loaded\":1,\"total\":10}",
          "{\"totalBytesSent\":0.5,\"totalBytesExpectedToSend\":10}", "{\"totalBytesSent\":1,\"totalBytesExpectedToSend\":2147483648}",
          "{\"totalBytesSent\":1,\"totalBytesExpectedToSend\":10,\"progress\":101}",
          "{\"totalBytesSent\":1,\"totalBytesExpectedToSend\":10,\"progress\":\"10\"}",
        ] {
        received.val = None
        let _ = on_progress(@val.HostProgress(raw))
        match received.val {
          Some(Err(error)) => assert_eq(error.kind, InvalidPayload)
          _ => fail("malformed progress payload was accepted: " + raw)
        }
      }
    _ => fail("upload_file must emit a progress-aware host effect")
  }
}

///|
test "page upload keeps progress live until completion or disposal" {
  let percentages : Array[Int32] = []
  let completions : Array[Bool] = []
  let upload = upload_file(
    UploadFileRequest::new("https://upload.example.test/file", "/tmp/x"),
    Emit(result => {
      completions.push(result is Ok(_))
      none
    }),
    on_progress=Emit(result => {
      percentages.push(
        match result {
          Ok(value) => value.percent
          Err(_) => -1
        },
      )
      none
    }),
  )
  let runtime = page(
      id="upload_test",
      route=route("pages/upload/test"),
      title="Upload",
      capabilities=[UploadFile],
      build=_ => Val::constant(button(on_tap=upload, event_key="send", "Send")),
    )
    .create_runtime()
    .unwrap()
  ignore(runtime.lifecycle("onLoad", "{}"))
  ignore(runtime.mount())
  let bytes = "{\"totalBytesSent\":1073741824,\"totalBytesExpectedToSend\":2147483647}"
  for phase in ["success", "failure", "dispose"] {
    let id = application_request_id(runtime.dispatch("send", "{}"))
    ignore(runtime.progress_effect(id, "{\"loaded\":0,\"total\":100}"))
    ignore(runtime.progress_effect(id, "{}"))
    ignore(runtime.progress_effect(id, bytes))
    ignore(
      runtime.progress_effect(
        id, "{\"loaded\":2147483647,\"total\":2147483647}",
      ),
    )
    assert_eq(percentages, [0, -1, 50, 100])
    if phase == "dispose" {
      assert_true(runtime.dispose().contains("CancelEffect"))
    } else {
      ignore(
        runtime.resolve_effect(
          id, phase, "{\"statusCode\":201,\"data\":\"ok\"}",
        ),
      )
    }
    ignore(runtime.progress_effect(id, bytes))
    ignore(runtime.resolve_effect(id, "failure", "{}"))
    assert_eq(percentages, [0, -1, 50, 100])
    percentages.clear()
  }
  assert_eq(completions, [true, false])
}
