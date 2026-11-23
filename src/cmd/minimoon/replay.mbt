///|
async fn run_replay(
  cwd : String,
  target : String?,
  scenario : String?,
  json : Bool,
) -> Unit {
  guard target is Some(app) && scenario is Some(file) else {
    fail("replay requires an app and a scenario.json")
  }
  let directory = resolve_from(cwd, app)
  let result = try {
    let dist = if @fs.exists(join_path(directory, "app.json")) {
      directory
    } else {
      let config = resolve_config_path(cwd, Some(app))
      let layout = @miniapp_tooling.watch_layout(config)
      join_path(layout.app_root, layout.dist)
    }
    @toolchain.collect_output(
      "vp",
      @toolchain.bun_args([
        "-e",
        @host_js.replay_source(),
        dist,
        resolve_from(cwd, file),
      ]),
      cwd~,
    )
  } catch {
    error => {
      replay_setup_error(error.to_string(), json~)
      return
    }
  }
  let (code, out, err) = result
  let report = out.text().trim().to_owned()
  if report == "" {
    replay_setup_error(err.text(), json~)
    return
  }
  if json || code != 0 {
    println(report)
  } else {
    let result = @json.parse(report)
    if result is Object(fields) && fields.get("steps") is Some(Array(steps)) {
      println(
        "Replay passed (" +
        steps.length().to_string() +
        " steps, simulated host).",
      )
    }
  }
  if code != 0 {
    @sys.exit(1)
  }
}

///|
fn replay_setup_error(message : String, json~ : Bool) -> Unit {
  if json {
    println(
      Json::object({
        "schemaVersion": 1,
        "host": "simulated-setData",
        "ok": false,
        "page": "",
        "steps": [],
        "checks": [],
        "writes": 0,
        "bytes": 0,
        "failure": {
          "index": -1,
          "op": "setup",
          "page": "",
          "message": Json::string(message),
          "expected": Json::null(),
          "actual": Json::null(),
        },
      }).stringify(),
    )
  } else {
    println("minimoon replay: " + message)
  }
  @sys.exit(1)
}
