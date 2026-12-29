///|
fn upgrade_module(source : String, changes : Array[String]) -> String raise {
  let versions = ["0.3.2", "0.3.3", "0.4.0", @versions.product_version()]
  let lines : Array[String] = []
  let mut found = false
  let mut imports = false
  for line in source.split("\n") {
    let code = line.split("#").next().unwrap_or("").trim()
    if code == "import {" {
      imports = true
    }
    if code == "}" {
      imports = false
    }
    let mut updated = line.to_owned()
    if imports && code.has_prefix("\"lampclaw/minimoon@") {
      guard !found else { raise Failure("moon.mod: multiple core imports") }
      found = true
      let version = versions
        .iter()
        .filter(v => {
          let token = ("lampclaw/minimoon@" + v).escape()
          code == token || code == token + ","
        })
        .next()
        .unwrap_or("")
      guard version != "" else {
        raise Failure(
          "moon.mod: custom or unsupported core import " + code.to_owned(),
        )
      }
      if version != @versions.product_version() {
        updated = updated.replace(
          old=("lampclaw/minimoon@" + version).escape(),
          new=("lampclaw/minimoon@" + @versions.product_version()).escape(),
        )
        changes.push(
          "moon.mod lampclaw/minimoon " +
          version +
          " -> " +
          @versions.product_version(),
        )
      }
    }
    lines.push(updated)
  }
  guard found else {
    raise Failure(
      "moon.mod: expected a Starter core dependency in import { ... }",
    )
  }
  lines.join("\n")
}

///|
fn upgrade_package(source : String, changes : Array[String]) -> String raise {
  let parsed = @json.parse(source)
  let target = @json.parse(starter_package_json())
  let initial = changes.length()
  let old : Map[String, Array[String]] = {
    "engines.node": [">=26.12.1", ">=26.13.1"],
    "devDependencies.@tailwindcss/cli": ["4.3.3"],
    "devDependencies.tailwindcss": ["4.3.3"],
    "devDependencies.postcss": ["8.5.32", "8.5.33"],
    "overrides.postcss": ["8.5.32", "8.5.33"],
    "overrides.source-map-js": ["1.2.2"],
    "devDependencies.weapp-tailwindcss": [
      "5.6.3", "5.7.5", "5.7.6", "5.7.8", "5.8.0",
    ],
    "devEngines.runtime.version": ["26.12.1"],
    "devEngines.packageManager.version": ["1.4.4", "1.4.5"],
  }
  fn merge(actual : Json, expected : Json, parent : String) -> Unit raise {
    guard actual is Object(fields) && expected is Object(template) else {
      raise Failure("package.json: expected an object at " + parent)
    }
    if parent == "overrides" &&
      fields.get("picomatch") is Some(String("npm:@ryotsu/picomatch@4.0.7-a")) {
      fields.remove("picomatch")
      changes.push("package.json overrides.picomatch -> remove Starter fork")
    }
    for key, next in template {
      if parent == "" && key == "private" {
        continue
      }
      let name = if parent == "" { key } else { parent + "." + key }
      let current = fields.get(key)
      if current == Some(next) {
        continue
      }
      match (current, next) {
        (None, String(_)) if name == "overrides.domutils" ||
          name == "overrides.postcss-selector-parser" => {
          fields[key] = next
          changes.push("package.json " + name + " -> " + next.stringify())
        }
        (Some(Object(_) as nested), Object(_)) => merge(nested, next, name)
        (Some(String(value)), String(_)) if old.get(name) is Some(versions) &&
          versions.contains(value) => {
          fields[key] = next
          changes.push(
            "package.json " + name + " " + value + " -> " + next.stringify(),
          )
        }
        _ =>
          raise Failure(
            "package.json conflict at " +
            name +
            ": " +
            current.map(v => v.stringify()).unwrap_or("(missing)") +
            ", expected Starter value or " +
            next.stringify(),
          )
      }
    }
  }
  merge(parsed, target, "")
  if changes.length() == initial {
    source
  } else {
    parsed.stringify(indent=2) + "\n"
  }
}

///|
async fn run_upgrade(cwd : String, target : String?, apply : Bool) -> Unit {
  let app = resolve_from(cwd, target.unwrap_or("."))
  let changes : Array[String] = []
  try {
    let module_source = @fs.read_file(join_path(app, "moon.mod")).text()
    let package_source = @fs.read_file(join_path(app, "package.json")).text()
    let next_module = upgrade_module(module_source, changes)
    let next_package = upgrade_package(package_source, changes)
    if changes.is_empty() {
      println("Starter dependencies are current.")
      return
    }
    for change in changes {
      println(change)
    }
    if apply {
      @build.replace_manifests(app, [
        ("moon.mod", module_source, next_module),
        ("package.json", package_source, next_package),
      ])
      println("Applied. Run vp install to refresh bun.lock, then rebuild.")
    } else {
      println(
        "Dry run. Run minimoon upgrade with --apply to write these changes.",
      )
    }
  } catch {
    error => {
      println("minimoon upgrade: \{error}")
      @env.exit(1)
    }
  }
}
