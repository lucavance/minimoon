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
      let _ = on_progress(@val.HostProgress("{\"loaded\":25,\"total\":100}"))
      match progress.val {
        Some(Ok(value)) => {
          assert_eq(value.loaded, 25)
          assert_eq(value.total, 100)
          assert_eq(value.percent, 25)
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
    @val.CmdHostEffectWithProgress(_, _, _, on_progress) => {
      let _ = on_progress(@val.HostProgress("{\"loaded\":3}"))
      match received.val {
        Some(Err(error)) => assert_eq(error.kind, InvalidPayload)
        _ => fail("malformed progress payload was accepted")
      }
    }
    _ => fail("upload_file must emit a progress-aware host effect")
  }
}
