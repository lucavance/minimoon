///|
const InstallCli = "moon install lampclaw/minimoon/cmd/minimoon@"

///|
async fn release_fact(root : String, key : String) -> String raise {
  let path = join(root, "docs/release_facts.json")
  guard @fs.exists(path) else { fail("missing docs/release_facts.json") }
  let value = @json.parse(@fs.read_file(path).text()) catch {
    _ => fail("docs/release_facts.json is not valid JSON")
  }
  match value {
    Object(fields) =>
      match fields.get(key) {
        Some(String(value)) => value
        _ => fail("docs/release_facts.json is missing string field " + key)
      }
    _ => fail("docs/release_facts.json must contain an object")
  }
}

///|
async fn module_version(path : String) -> String raise {
  let lines = @fs.read_file(path).text().split("\n").collect()
  for line in lines {
    if line.trim().has_prefix("version = \"") {
      let value = line.trim()[11:]
      guard value.split_once("\"") is Some((version, _)) else {
        fail("invalid version declaration in " + path)
      }
      return version.to_owned()
    }
  }
  fail("missing version declaration in " + path)
}

///|
async fn validate_release_facts(root : String) -> Unit raise {
  let ui = @fs.read_file(join(root, "ui/moon.mod")).text()
  let source_version = module_version(join(root, "moon.mod"))
  let ui_version = module_version(join(root, "ui/moon.mod"))
  guard source_version == (release_fact(root, "sourceCore")) else {
    fail("moon.mod does not match docs/release_facts.json sourceCore")
  }
  guard ui_version == (release_fact(root, "sourceUi")) else {
    fail("ui/moon.mod does not match docs/release_facts.json sourceUi")
  }
  guard ui.contains("lampclaw/minimoon@" + (release_fact(root, "publishedUiCore"))) else {
    fail("ui/moon.mod does not match docs/release_facts.json publishedUiCore")
  }
}

///|
fn render_onboarding(
  path : String,
  markdown : String,
  version : String,
) -> String raise {
  let start = "<!-- minimoon:onboarding:start -->"
  let end = "<!-- minimoon:onboarding:end -->"
  guard markdown.split(start).collect() is [before, rest] &&
    !before.contains(end) &&
    rest.split(end).collect() is [_, after] else {
    fail(path + ": expected one onboarding block")
  }
  let example =
    $|```bash
    $|\{InstallCli}\{version}
    $|minimoon --version
    $|# minimoon \{version} (...)
    $|minimoon init my-app
    $|cd my-app
    $|moon update
    $|vp install
    $|minimoon build .
    $|minimoon verify . --candidate
    $|```
  "\{before}\{start}\n\{example}\n\{end}\{after}"
}

///|
async fn onboarding_docs(root : String, check~ : Bool) -> Unit {
  validate_release_facts(root)
  let version = release_fact(root, "publishedCli")
  let expected : Map[String, String] = Map([])
  for
    (source, mirror) in [
      ("README.mbt.md", Some("README.md")),
      ("README.zh-CN.mbt.md", Some("README.zh-CN.md")),
      ("docs/guides/miniapp_quickstart.md", None),
    ] {
    let content = @fs.read_file(join(root, source)).text()
    let rendered = render_onboarding(source, content, version)
    expected[source] = rendered
    if mirror is Some(path) {
      expected[path] = rendered
    }
  }
  for path, content in expected {
    let file = join(root, path)
    if !@fs.exists(file) || @fs.read_file(file).text() != content {
      guard !check else {
        fail(
          path +
          ": run vp run docs:onboarding to sync the published CLI instructions",
        )
      }
      write(file, content)
    }
  }
}
