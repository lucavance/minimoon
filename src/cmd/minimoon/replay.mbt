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
  let dist = if @fs.exists(join_path(directory, "app.json")) {
    directory
  } else {
    let config = resolve_config_path(cwd, Some(app))
    let layout = @miniapp_tooling.watch_layout(config)
    join_path(layout.app_root, layout.dist)
  }
  let (code, out, err) = @toolchain.collect_output(
    "vp",
    @toolchain.bun_args([
      "-e",
      @host_js.replay_source(),
      dist,
      resolve_from(cwd, file),
    ]),
    cwd=dist,
  )
  let report = out.text().trim().to_owned()
  if report == "" {
    println("minimoon replay: " + err.text())
    @sys.exit(1)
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
