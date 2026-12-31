///|
fn json_field(value : Json, key : String) -> Json raise {
  match value {
    Object(fields) =>
      match fields.get(key) {
        Some(value) => value
        None => fail("missing JSON field: " + key)
      }
    _ => fail("expected JSON object while reading field: " + key)
  }
}

///|
fn json_string(value : Json, key : String) -> String raise {
  match json_field(value, key) {
    String(value) => value
    _ => fail("expected string JSON field: " + key)
  }
}

///|
async fn upstream_facts(root : String) -> Array[(String, String, String)] raise {
  let path = join(root, "docs/reference/upstream_facts.json")
  let document = @json.parse(@fs.read_file(path).text()) catch {
    _ => fail(path + " is not valid JSON")
  }
  ["rabbita", "xilem"].map(provider => {
    let record = json_field(document, provider)
    (
      provider,
      json_string(record, "remote"),
      json_string(record, "commit"),
    )
  })
}

///|
async fn check_upstream(root : String) -> Unit raise {
  for (provider, remote, expected) in upstream_facts(root) {
    let (code, stdout, stderr) = @toolchain.collect_output(
      "git",
      ["ls-remote", remote, "HEAD"],
      cwd=root,
    )
    guard code == 0 else {
      fail(
        provider +
        " upstream lookup failed: " +
        stderr.text().trim().to_owned(),
      )
    }
    let actual = stdout.text().trim().split_once("\t").map(pair => pair.0.to_owned()).unwrap_or("")
    guard actual == expected else {
      fail(
        provider +
        " upstream advanced to " +
        actual +
        "; review docs/reference/upstream_facts.json before release",
      )
    }
    println(provider + " upstream audit is current at " + expected)
  }
}
