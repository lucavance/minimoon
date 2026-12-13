///|
/// A validated source configuration. Physical staging paths are kept separate
/// from the original application paths used by MoonBit and Tailwind.
struct PreparedBuild {
  config_file : String
  document : ConfigDocument
  app_root : String
  dist : String
  source_wxss : String
  tailwind_input : String
}

///|
/// Physical paths for a single generation, including the destinations of a staged build.
pub(all) struct BuildOutputs {
  config : String
  app_root : String
  input : String
  dist : String
  final_dist : String
  generated : String
  source : String
  final_source : String
}

///|
fn PreparedBuild::outputs(
  self : PreparedBuild,
  staging_root : String?,
) -> BuildOutputs raise {
  let app_root = self.app_root
  let final_dist = join(app_root, self.dist)
  let final_source = join(app_root, self.source_wxss)
  let dist = match staging_root {
    Some(root) => join(root, "dist")
    None => final_dist
  }
  let source = match staging_root {
    None => final_source
    Some(root) =>
      if contains_path(self.dist, self.source_wxss) {
        join(dist, Path::relative(final_source, base=final_dist).to_string())
      } else {
        join(root, "source.wxss")
      }
  }
  {
    config: self.config_file,
    app_root,
    input: join(app_root, self.tailwind_input),
    dist,
    final_dist,
    generated: join(staging_root.unwrap_or(app_root), "generated"),
    source,
    final_source,
  }
}

///|
pub struct GeneratedBuild {
  paths : BuildOutputs
  name : String
  theme : String
  resources_wxss : String
  routes : Array[String]
  contracts : Array[Json]
  manifest : Json
}

///|
fn GeneratedBuild::metadata(self : GeneratedBuild) -> Json {
  let paths = self.paths
  Json::object({
    "schemaVersion": json_int(@versions.app_contract_version()),
    "name": Json::string(self.name),
    "configPath": Json::string(paths.config),
    "fixtureDirAbs": Json::string(paths.app_root),
    "distDirAbs": Json::string(paths.dist),
    "distDirFinalAbs": Json::string(paths.final_dist),
    "generatedDirAbs": Json::string(paths.generated),
    "tailwindInputAbs": Json::string(paths.input),
    "sourceWxssAbs": Json::string(paths.source),
    "sourceWxssFinalAbs": Json::string(paths.final_source),
    "componentTheme": Json::string(self.theme),
    "resourcesWxss": Json::string(self.resources_wxss),
    "appMetadata": Json::object({
      "pages": Json::array(
        self.routes.map(route => Json::object({ "route": Json::string(route) })),
      ),
    }),
    "contracts": Json::array(self.contracts),
    "manifest": self.manifest,
  })
}

///|
pub fn PreparedBuild::app_root(self : PreparedBuild) -> String {
  self.app_root
}

///|
/// Native development inputs and outputs, validated by the build path policy.
pub struct WatchLayout {
  config : String
  app_root : String
  tailwind_input : String
  dist : String
  source_wxss : String
  tailwind_temporary : String
}

///|
pub async fn watch_layout(config_path : String) -> WatchLayout {
  let prepared = prepare_build(config_path)
  {
    config: Path::basename(prepared.config_file).to_owned(),
    app_root: prepared.app_root,
    tailwind_input: prepared.tailwind_input,
    dist: prepared.dist,
    source_wxss: prepared.source_wxss,
    tailwind_temporary: join(
      dirname(prepared.tailwind_input),
      ".minimoon-tailwind-input.css",
    ),
  }
}

///|
pub fn WatchLayout::accepts(self : WatchLayout, path : String) -> Bool {
  if path == self.config || path == self.tailwind_input {
    return true
  }
  !contains_path(self.dist, path) &&
  path != self.source_wxss &&
  path != self.tailwind_temporary
}

///|
fn contains_path(parent : String, child : String) -> Bool {
  parent == child || child.has_prefix(parent + "/")
}

///|
fn normalized_output_path(value : String) -> String {
  Path::normalize(app_relative_path(value, "build output"))
  .to_string()
  .replace_all(old="\\", new="/")
}

///|
fn output_path_problem(
  dist : String,
  source_wxss : String,
  tailwind_input : String,
  config_name : String,
  source_paths~ : Array[String] = ["src"],
) -> (String, String)? {
  let tailwind_temporary = join(
    dirname(tailwind_input),
    ".minimoon-tailwind-input.css",
  )
  if tailwind_input == tailwind_temporary {
    return Some(
      (
        "tailwindInput", "tailwindInput must not use the reserved Tailwind temporary filename",
      ),
    )
  }
  let reserved = [
    "src", "generated", "_build", ".minimoon-tmp", ".git", ".mooncakes", "node_modules",
    "moon.mod", "moon.work", "package.json", "bun.lock", "bun.lockb", config_name,
    tailwind_input, tailwind_temporary, ..source_paths,
  ]
  if dist == "." ||
    reserved.any(path => contains_path(dist, path) || contains_path(path, dist)) {
    return Some(
      (
        "distDir", "distDir overlaps application inputs or reserved output paths",
      ),
    )
  }
  let protected_source = [
    "src",
    "_build",
    ".minimoon-tmp",
    ".git",
    ".mooncakes",
    "node_modules",
    "moon.mod",
    "moon.work",
    "package.json",
    "bun.lock",
    "bun.lockb",
    config_name,
    tailwind_input,
    tailwind_temporary,
    ..source_paths,
    "generated/manifest.json",
    "generated/expected_set_data.json",
    "generated/smoke_checklist.json",
    "generated/release_summary.json",
    "generated/diagnostics.json",
    "generated/verify_report.json",
    "generated/devtools.evidence.json",
    dist + "/project.private.config.json",
  ]
  if source_wxss == "." ||
    source_wxss == "generated" ||
    protected_source.any(path => {
      contains_path(source_wxss, path) || contains_path(path, source_wxss)
    }) ||
    (source_wxss.has_prefix("generated/") && !source_wxss.has_suffix(".wxss")) ||
    contains_path(source_wxss, dist) {
    return Some(
      (
        "sourceWxss", "sourceWxss overlaps application inputs or reserved output paths",
      ),
    )
  }
  if contains_path(dist, source_wxss) && !source_wxss.has_suffix(".wxss") {
    return Some(
      ("sourceWxss", "sourceWxss inside distDir must name a WXSS file"),
    )
  }
  None
}

///|
/// Reject symlink traversal, including dangling links, before writing or
/// renaming an output. Missing ancestors are safe and are created later.
pub async fn validate_output_path(
  app_root : String,
  relative : String,
  directory : Bool,
) -> Unit {
  let parts = relative.split("/").collect()
  let mut current = app_root
  for index, part in parts {
    guard part != "" && part != "." && part != ".." else {
      raise Failure("invalid build output path: " + relative)
    }
    if !@fs.readdir(current, include_hidden=true).contains(part.to_owned()) {
      return
    }
    current = join(current, part.to_owned())
    let kind = @fs.kind(current, follow_symlink=false)
    let expected = if index < parts.length() - 1 || directory {
      @fs.Directory
    } else {
      @fs.Regular
    }
    guard kind == expected else {
      raise Failure(
        "build output must not traverse symlinks or replace a different file kind: " +
        current,
      )
    }
  }
}

///|
fn module_source_directory(source : String) -> String? raise {
  for line in source.split("\n") {
    if line.split_once("=") is Some((key, rest)) && key.trim() == "source" {
      let literal = rest.trim()
      guard literal.length() >= 2 && (literal[0] == '"' || literal[0] == '\'') else {
        raise Failure("moon.mod source must be a quoted relative directory")
      }
      let quote = literal[0]
      let mut escaped = false
      for index in 1..<literal.length() {
        let char = literal[index]
        if char == quote && !escaped {
          let tail = literal[index + 1:].trim()
          guard tail == "" || tail.has_prefix("#") else {
            raise Failure("unexpected text after moon.mod source directory")
          }
          let value = if quote == '\'' {
            literal[1:index].to_owned()
          } else {
            match @json.parse(literal[:index + 1]) {
              String(value) => value
              _ => raise Failure("moon.mod source must be a string")
            }
          }
          guard valid_app_path(value) else {
            raise Failure("moon.mod source must stay inside the application")
          }
          return Some(normalized_output_path(value))
        }
        escaped = quote == '"' && char == '\\' && !escaped
      }
      raise Failure("unterminated moon.mod source directory")
    }
  }
  None
}

///|
async fn application_source_paths(
  app_root : String,
  raw : Json,
) -> Array[String] {
  let paths : Array[String] = []
  if module_source_directory(@fs.read_file(join(app_root, "moon.mod")).text())
    is Some(directory) &&
    directory != "." {
    paths.push(directory)
  }
  // Default/root source layouts still protect every explicitly declared page
  // and application package, as well as module-root MoonBit source files.
  for name in @fs.readdir(app_root, include_hidden=true) {
    if name.has_suffix(".mbt") || name == "moon.pkg" {
      paths.push(name)
    }
  }
  for page in array(raw, "pages") {
    paths.push(normalized_output_path(string(page, "package")))
  }
  if raw is Object(fields) && fields.get("application") is Some(application) {
    paths.push(normalized_output_path(string(application, "package")))
  }
  paths
}

///|
pub async fn prepare_build(config_path : String) -> PreparedBuild {
  let config_file = Path::normalize(config_path).to_string()
  let app_root = dirname(config_file)
  // Diagnostics themselves are an output and must not follow a user symlink.
  validate_output_path(app_root, "generated/diagnostics.json", false)
  let document = load_config_document(config_file)
  let raw = document.value
  let dist = normalized_output_path(string(raw, "distDir", fallback="dist"))
  let source_wxss = normalized_output_path(
    string(raw, "sourceWxss", fallback="styles/app.wxss"),
  )
  let tailwind_input = normalized_output_path(
    string(raw, "tailwindInput", fallback="styles/tailwind.css"),
  )
  let config_name = Path::basename(config_file).to_owned()
  match
    output_path_problem(
      dist,
      source_wxss,
      tailwind_input,
      config_name,
      source_paths=application_source_paths(app_root, raw),
    ) {
    Some((field, problem)) => {
      let message = write_config_issue(
        document,
        config_file,
        "MMN1012",
        problem,
        "/" + field,
        "Keep output paths separate from source, configuration and build temporary directories.",
      )
      raise Failure(message)
    }
    None => ()
  }
  for
    (path, directory) in [
      (dist, true),
      (source_wxss, false),
      ("_build/minimoon-build", true),
      ("_build/minimoon-build/build.lock", false),
      (join(dirname(tailwind_input), ".minimoon-tailwind-input.css"), false),
      ("generated/manifest.json", false),
      ("generated/expected_set_data.json", false),
      ("generated/smoke_checklist.json", false),
      ("generated/release_summary.json", false),
      (dist + "/project.private.config.json", false),
    ] {
    validate_output_path(app_root, path, directory)
  }
  { config_file, document, app_root, dist, source_wxss, tailwind_input, }
}

///|
pub async fn write_build_failure(
  config_file : String,
  message : String,
) -> Unit {
  // Preserve a more precise configuration/compiler diagnostic when one exists.
  let file = join(dirname(config_file), "generated/diagnostics.json")
  validate_output_path(
    dirname(config_file),
    "generated/diagnostics.json",
    false,
  )
  let current = if @fs.exists(file) {
    Some(@fs.read_file(file).text())
  } else {
    None
  }
  if current is Some(text) {
    let precise = @json.parse(text) catch { _ => Json::null() }
    if precise is Object(fields) &&
      fields.get("status") == Some(Json::string("failed")) {
      return
    }
  }
  write_config_diagnostics(config_file, [
    {
      code: "MMN2003",
      message,
      file: config_file,
      line: 1,
      column: 1,
      json_pointer: "",
      hint: "Fix the build error and rebuild the application.",
    },
  ])
}
