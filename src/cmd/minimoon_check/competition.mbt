///|
async fn competition_suite(root : String) -> Unit {
  let temp = check_temporary("minimoon-replay")
  defer cleanup_check_temporary(temp)
  let bin = join(temp, "bin")
  @fs.mkdir(bin, permission=0o755)
  run(root, "Install replay CLI", "moon", [
    "install", "--bin", bin, "--path", "src/cmd/minimoon",
  ])
  let executable = join(bin, "minimoon")
  competition_replays(root, executable, temp)
  historical_starter_upgrades(root, executable, temp)
}

///|
async fn replay_report(
  executable : String,
  app : String,
  scenario : String,
  success~ : Bool = true,
) -> Json {
  let (code, out, err) = @toolchain.collect_output(
    executable,
    ["replay", app, scenario, "--json"],
    cwd=app,
  )
  let result = @json.parse(out.text()) catch {
    error =>
      raise Failure(
        "invalid replay report: \{error}, " + out.text() + err.text(),
      )
  }
  guard (code == 0) == success &&
    json_field(result, "ok") == Json::boolean(success) else {
    raise Failure("replay result for " + scenario + ": " + result.stringify())
  }
  result
}

///|
async fn competition_replays(
  root : String,
  executable : String,
  temp : String,
) -> Unit {
  let workbench = "examples/miniapp_draft_workbench"
  let native = join(temp, "native-reference")
  let reports = join(root, "_build/competition")
  let routes = [
    "pages/draft_editor/draft_editor", "pages/runtime_lab/runtime_lab",
  ]
  write_ui_consumer_file(native, "app.js", "App({})\n")
  write_ui_consumer_file(
    native,
    "app.json",
    Json::object({ "pages": Json::array(routes.map(Json::string)) }).stringify(),
  )
  for route in routes {
    write_ui_consumer_file(
      native,
      route + ".js",
      @host_validation.native_reference_page(),
    )
  }
  let frozen = join(
    competition_checkout(root, temp, competition_baseline),
    workbench + "/dist",
  )
  let comparisons : Array[Json] = []
  for
    name in [
      "typing", "keyed-reorder", "save-retry", "stale-reply", "unload-late",
    ] {
    let scenario = join(root, workbench + "/scenarios/" + name + ".json")
    let actual = replay_report(executable, join(root, workbench), scenario)
    let reference = replay_report(executable, native, scenario)
    let baseline = replay_report(executable, frozen, scenario)
    guard json_field(actual, "checks") == json_field(reference, "checks") &&
      json_field(actual, "checks") == json_field(baseline, "checks") else {
      raise Failure("logical replay mismatch: " + name)
    }
    for
      (label, result) in [
        ("candidate", actual),
        ("baseline", baseline),
        ("native", reference),
      ] {
      write_ui_consumer_file(
        reports,
        label + "-" + name + ".json",
        result.stringify(indent=2) + "\n",
      )
    }
    comparisons.push({
      "scenario": Json::string(name),
      "candidateWrites": json_field(actual, "writes"),
      "baselineWrites": json_field(baseline, "writes"),
      "baselineBytes": json_field(baseline, "bytes"),
      "nativeWrites": json_field(reference, "writes"),
      "candidateBytes": json_field(actual, "bytes"),
      "nativeBytes": json_field(reference, "bytes"),
    })
  }
  write_ui_consumer_file(
    reports,
    "comparison.json",
    Json::object({
      "schemaVersion": Json::number(1),
      "baselineCommit": Json::string(competition_baseline),
      "candidateCommit": Json::string(
        performance_command(root, "git", ["rev-parse", "HEAD"]),
      ),
      "sourceStatus": Json::string(
        performance_command(root, "git", ["status", "--porcelain"]),
      ),
      "host": Json::string("simulated-setData"),
      "reference": Json::string(
        "Handwritten native Page with only the business fields exercised by the scenarios",
      ),
      "toolchain": Json::object({
        "moon": Json::string(
          performance_command(root, "moon", ["version", "--all"]),
        ),
        "vp": Json::string(performance_command(root, "vp", ["--version"])),
        "node": Json::string(
          performance_command(root, "vp", ["node", "--version"]),
        ),
        "bun": Json::string(
          performance_command(root, "vp", @toolchain.bun_args(["--version"])),
        ),
      }),
      "baselineFingerprints": Json::object({
        "workbench": json_field(
          @json.parse(
            performance_command(root, "git", [
              "show",
              competition_baseline +
              ":" +
              workbench +
              "/generated/verify_report.json",
            ]),
          ),
          "artifactFingerprint",
        ),
        "uiShowcase": json_field(
          @json.parse(
            performance_command(root, "git", [
              "show",
              competition_baseline +
              ":ui/examples/showcase/generated/verify_report.json",
            ]),
          ),
          "artifactFingerprint",
        ),
      }),
      "buildMode": json_field(
        read_json(root, workbench + "/generated/release_summary.json"),
        "mode",
      ),
      "fingerprints": Json::object({
        "workbench": Json::string(
          @verify.artifact_fingerprint(join(root, workbench)),
        ),
        "uiShowcase": Json::string(
          @verify.artifact_fingerprint(join(root, "ui/examples/showcase")),
        ),
      }),
      "reproduce": Json::string("vp run minimoon check --suite replay"),
      "scenarios": Json::array(comparisons),
    }).stringify(indent=2) +
    "\n",
  )
  let scenario = join(root, workbench + "/scenarios/typing.json")
  for
    (revision, success) in [
      ("f0b92f95afd30aa0bacedf16620282d22ed3745f", false),
      ("9038cd141169f9978580518a6f963b8eab1fd67f", true),
    ] {
    let archive = join(temp, revision + ".zip")
    let checkout = join(temp, revision)
    run(root, "Read historical host artifacts " + revision, "git", [
      "archive",
      "--format=zip",
      "-o",
      archive,
      revision,
      workbench + "/dist",
    ])
    run(root, "Unpack exact historical host bytes", "unzip", [
      "-q", archive, "-d", checkout,
    ])
    let result = replay_report(
      executable,
      join(checkout, workbench + "/dist"),
      scenario,
      success~,
    )
    if !success {
      let failure = json_field(result, "failure")
      guard json_string(failure, "message") == "inputWrites" &&
        json_field(failure, "actual") == ["props"] else {
        raise Failure("unexpected pre-fix failure: " + failure.stringify())
      }
    }
    write_ui_consumer_file(
      reports,
      revision + ".json",
      result.stringify(indent=2) + "\n",
    )
  }
}

///|
async fn packaged_replay_gate(
  root : String,
  executable : String,
  app : String,
) -> Unit {
  run(
    root,
    "Diagnose the isolated archive consumer",
    executable,
    ["doctor", app, "--json"],
    cwd=app,
  )
  run(
    root,
    "Preview an upgrade of the archive consumer",
    executable,
    ["upgrade", app],
    cwd=app,
  )
  run(
    root,
    "Scaffold an independent typed page",
    executable,
    ["add", "page", "archive_demo", "--title", "Archive demo"],
    cwd=app,
  )
  let file = "src/pages/archive_demo/page.mbt"
  let original = @fs.read_file(join(app, file)).text()
  let next = original
    .replace(
      old="@minimoon.h1(\"Archive demo\")",
      new="@minimoon.h1(if source == Some(\"consumer\") { \"已识别的来源\" } else { \"访客\" })",
    )
    .replace(old="_source", new="source")
  guard next != original else {
    raise Failure("could not locate generated page heading")
  }
  write_ui_consumer_file(app, file, next)
  run(
    root,
    "Build edited archive consumer",
    executable,
    ["build", app],
    cwd=app,
  )
  let scenario = join(app, "acceptance.json")
  write_ui_consumer_file(
    app,
    "acceptance.json",
    (
      #|{"schemaVersion":1,"page":"pages/archive_demo/archive_demo","steps":[{"op":"load","input":{"from":"consumer"}},{"op":"assert","check":"text","text":"已识别的来源","expected":true}]}
    ),
  )
  let first = replay_report(executable, app, scenario)
  guard first == replay_report(executable, app, scenario) else {
    raise Failure("archive replay changed on repetition")
  }
  let from_guest = "guest.json"
  write_ui_consumer_file(
    app,
    from_guest,
    (
      #|{"schemaVersion":1,"page":"pages/archive_demo/archive_demo","steps":[{"op":"load","input":{}},{"op":"assert","check":"text","text":"访客","expected":true}]}
    ),
  )
  ignore(replay_report(executable, app, join(app, from_guest)))
  let (code, output, _) = @toolchain.collect_output(
    executable,
    ["replay", join(app, "missing-app"), scenario, "--json"],
    cwd=app,
  )
  let failure = json_field(@json.parse(output.text()), "failure")
  guard code != 0 && json_string(failure, "op") == "setup" else {
    raise Failure("missing replay app must produce a JSON setup error")
  }
  let distribution = Path::dirname(app).to_string()
  let replay_app = join(distribution, "workbench-replay")
  let workbench = join(root, "examples/miniapp_draft_workbench")
  copy_ui_packaging_tree(join(workbench, "dist"), replay_app)
  for
    name in [
      "typing", "save-retry", "stale-reply", "unload-late", "keyed-reorder",
    ] {
    let relative = "scenarios/" + name + ".json"
    write_ui_consumer_file(
      replay_app,
      relative,
      @fs.read_file(join(workbench, relative)).text(),
    )
    let file = join(replay_app, relative)
    let trace = replay_report(executable, replay_app, file)
    guard trace == replay_report(executable, replay_app, file) else {
      raise Failure("packaged CLI replay changed on repetition: " + name)
    }
  }
}
