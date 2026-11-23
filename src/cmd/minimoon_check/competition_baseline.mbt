///|
let competition_baseline = "7b3d98ee03f0ef056c1fa3fbee4c171c8cc75880"

///|
async fn competition_checkout(
  root : String,
  temp : String,
  revision : String,
) -> String {
  let archive = join(temp, revision + ".zip")
  let checkout = join(temp, revision)
  if @fs.exists(checkout) {
    return checkout
  }
  run(root, "Read frozen source " + revision, "git", [
    "archive", "--format=zip", "-o", archive, revision,
  ])
  run(root, "Extract frozen source", "unzip", ["-q", archive, "-d", checkout])
  checkout
}

///|
async fn historical_starter_upgrades(
  root : String,
  executable : String,
  temp : String,
) -> Unit {
  for
    revision in [
      "0b0b2f22258319d017bc3f38d105f06171b982d5", competition_baseline,
    ] {
    let old = competition_checkout(root, temp, revision)
    let bin = join(old, "_build/old-cli")
    @fs.mkdir(bin, permission=0o700, recursive=true)
    run(
      root,
      "Build original Starter CLI",
      "moon",
      ["install", "--bin", bin, "--path", "src/cmd/minimoon"],
      cwd=old,
    )
    let app = join(temp, "starter-" + revision)
    run(
      root,
      "Create an original Starter",
      join(bin, "minimoon"),
      ["init", app],
      cwd=old,
    )
    let managed = ["moon.mod", "package.json"]
    write_ui_consumer_file(
      app, "dist/project.private.config.json", "{\"localTest\":true}",
    )
    let business = [
      "src/pages/home/page.mbt", "src/pages/details/page.mbt", "styles/tailwind.css",
      "dist/project.private.config.json",
    ]
    let snapshot = async fn(files : Array[String]) {
      let result : Array[Bytes] = []
      for path in files {
        result.push(@fs.read_file(join(app, path)).binary())
      }
      result
    }
    let before = snapshot(managed)
    let originals = snapshot(business)
    run(
      root,
      "Preview managed manifest changes",
      executable,
      ["upgrade", app],
      cwd=app,
    )
    guard snapshot(managed) == before else {
      raise Failure("upgrade preview changed an original Starter")
    }
    run(
      root,
      "Upgrade original Starter",
      executable,
      ["upgrade", app, "--apply"],
      cwd=app,
    )
    let after = snapshot(managed)
    guard before[0] != after[0] && before[1] != after[1] else {
      raise Failure("original Starter missing a manifest upgrade")
    }
    run(
      root,
      "Repeat upgrade",
      executable,
      ["upgrade", app, "--apply"],
      cwd=app,
    )
    guard snapshot(managed) == after && snapshot(business) == originals else {
      raise Failure("upgrade changed application content or was not idempotent")
    }
  }
}

///|
/// The frozen source and current checkout use exactly the same workloads and process environment.
async fn comparison_suite(root : String) -> Unit {
  let temp = check_temporary("minimoon-comparison")
  defer cleanup_check_temporary(temp)
  let old = competition_checkout(root, temp, competition_baseline)
  let retained = "src/authoring_retained_performance_wbtest.mbt"
  write_ui_consumer_file(
    old,
    retained,
    @fs.read_file(join(root, retained)).text(),
  )
  let benchmark = "src/authoring_performance_wbtest.mbt"
  guard @fs.read_file(join(root, benchmark)).binary() ==
    @fs.read_file(join(old, benchmark)).binary() else {
    raise Failure(
      "queue and whole-page comparison must use identical benchmark code",
    )
  }
  let samples : Array[Json] = []
  let command = [
    "bench", benchmark, retained, "--target", "js", "--release", "--no-parallelize",
  ]
  for round in 1..<6 {
    for (label, checkout) in [("baseline", old), ("candidate", root)] {
      let (code, stdout, stderr) = @toolchain.collect_output(
        "moon",
        command,
        cwd=checkout,
      )
      guard code == 0 else {
        raise Failure(
          "benchmark in " + label + ": " + stderr.text() + stdout.text(),
        )
      }
      let observations : Array[Json] = []
      let retained_rows : Array[Json] = []
      for line in stdout.text().split("\n") {
        if line.strip_prefix("MINIMOON_PERF ") is Some(row) {
          observations.push(@json.parse(row))
        }
        if line.strip_prefix("MINIMOON_RETAINED ") is Some(row) &&
          row.split_once(" ") is Some((nodes, values)) {
          retained_rows.push({
            "scenario": "retained",
            "nodes": @json.parse(nodes),
            "summaries": @json.parse(values),
          })
        }
      }
      validate_performance_observations(observations)
      guard retained_rows.map(row => json_field(row, "nodes")) ==
        [100, 500, 2000] else {
        raise Failure("missing retained Page benchmark")
      }
      observations.append(retained_rows)
      write_ui_consumer_file(
        root,
        "_build/competition/timings/" + label + "-" + round.to_string() + ".txt",
        stdout.text() + stderr.text(),
      )
      samples.push({
        "kind": Json::string(label),
        "sample": Json::number(round.to_double()),
        "entries": Json::array(observations),
      })
      println("Recorded " + label + " " + round.to_string() + "/5")
    }
  }
  write_ui_consumer_file(
    root,
    "_build/competition/timings/comparison.json",
    Json::object({
      "schemaVersion": Json::number(1),
      "unit": "microseconds",
      "baselineCommit": Json::string(competition_baseline),
      "metadata": performance_metadata(root),
      "command": Json::string("moon " + command.join(" ")),
      "reproduce": "vp run minimoon check --suite comparison",
      "samples": Json::array(samples),
    }).stringify(indent=2) +
    "\n",
  )
}
