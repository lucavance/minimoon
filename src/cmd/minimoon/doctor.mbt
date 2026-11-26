///|
async fn run_doctor(cwd : String, target : String?, json : Bool) -> Unit {
  let supplied = resolve_from(cwd, target.unwrap_or("."))
  let directory = (try @fs.kind(supplied) catch {
      _ => None
    } noraise {
      kind => Some(kind)
    }) ==
    Some(@fs.Directory)
  let config = if directory {
    join_path(supplied, "miniapp.minimoon.json")
  } else {
    supplied
  }
  let app_dir = dirname(config)
  let checks : Array[Json] = []
  let problems = Ref(0)
  let record = fn(id : String, ok : Bool, detail : String, remedy : String) {
    if !ok {
      problems.val += 1
    }
    checks.push({
      "id": Json::string(id),
      "ok": Json::boolean(ok),
      "detail": Json::string(detail),
      "remedy": Json::string(if ok { "" } else { remedy }),
    })
    if !json {
      println((if ok { "OK   " } else { "FAIL " }) + id + "  " + detail)
      if !ok {
        println("     " + remedy)
      }
    }
  }
  let versions = try {
    let (code, out, err) = @process.collect_output("moon", ["version", "--all"])
    if code == 0 {
      out.text()
    } else {
      err.text()
    }
  } catch {
    err => "\{err}"
  }
  let compiler_ok = [
    ("moon", @versions.moon_version),
    ("moonc", @versions.moonc_version),
    ("moonrun", @versions.moon_version),
  ].all(item => {
    versions
    .split("\n")
    .any(line => {
      line == item.0 + " " + item.1 ||
      line.has_prefix(item.0 + " " + item.1 + " ")
    })
  })
  record(
    "compiler",
    compiler_ok,
    versions.trim().to_owned(),
    "Install MoonBit " +
    @versions.moonc_version +
    " and check PATH with moon version --all.",
  )
  let bun = try {
    let (code, out, err) = @toolchain.collect_output(
      "vp",
      @toolchain.bun_args(["--version"]),
      cwd=if @fs.exists(app_dir) { app_dir } else { cwd },
    )
    if code == 0 {
      out.text().trim().to_owned()
    } else {
      err.text()
    }
  } catch {
    err => "\{err}"
  }
  record(
    "managed-bun",
    bun == @versions.bun_version,
    bun,
    "Install vp " +
    @versions.vp_version +
    ", unset VP_BYPASS, and run vp env on bun.",
  )
  let mut node_root = app_dir
  while !@fs.exists(join_path(node_root, "node_modules/.bin/tailwindcss")) &&
        dirname(node_root) != node_root {
    node_root = dirname(node_root)
  }
  let dependencies = @fs.exists(
      join_path(node_root, "node_modules/.bin/tailwindcss"),
    ) &&
    @fs.exists(join_path(node_root, "node_modules/weapp-tailwindcss")) &&
    @fs.exists(join_path(node_root, "node_modules/postcss"))
  record(
    "frontend-dependencies", dependencies, node_root, "Run vp install in the MiniApp directory.",
  )
  let config_error = try {
    ignore(@miniapp_tooling.prepare_build(config))
    None
  } catch {
    err => Some("\{err}")
  }
  record(
    "app-config",
    config_error is None,
    config_error.unwrap_or(config),
    "Pass the app directory or a valid App Contract v11 config file.",
  )
  if json {
    println(
      Json::object({
        "schemaVersion": 1,
        "ok": Json::boolean(problems.val == 0),
        "checks": Json::array(checks),
      }).stringify(),
    )
  }
  if problems.val != 0 {
    @env.exit(1)
  }
}
