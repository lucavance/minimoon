///|
priv struct StylesheetBuild {
  config : String
  input : String
  source : String
  dist : String
  theme : String
  resources : String
  routes : Array[Json]
}

///|
fn StylesheetBuild::from_generated(build : Json) -> StylesheetBuild {
  {
    config: string(build, "configPath"),
    input: string(build, "tailwindInputAbs"),
    source: string(build, "sourceWxssAbs"),
    dist: string(build, "distDirAbs"),
    theme: string(build, "componentTheme"),
    resources: string(build, "resourcesWxss"),
    routes: array(field(build, "appMetadata"), "pages").map(page => {
      field(page, "route")
    }),
  }
}

///|
fn StylesheetBuild::from_build(
  build : @miniapp_tooling.GeneratedBuild,
) -> StylesheetBuild {
  {
    config: build.paths.config,
    input: build.paths.input,
    source: build.paths.source,
    dist: build.paths.dist,
    theme: build.theme,
    resources: build.resources_wxss,
    routes: build.routes.map(Json::string),
  }
}

///|
priv struct StyleCheckpoint {
  style : StylesheetBuild
  outputs : Map[String, (Int64, Int32)]
}

///|
/// A single watcher owns this checkpoint. A missing, replaced or externally
/// rebuilt artifact invalidates it before a stylesheet can be promoted.
struct DevSession {
  mut previous : StyleCheckpoint?
}

///|
pub fn DevSession::new() -> DevSession {
  { previous: None, }
}

///|
pub fn DevSession::invalidate(self : DevSession) -> Unit {
  self.previous = None
}

///|
async fn style_output_times(
  style : StylesheetBuild,
) -> Map[String, (Int64, Int32)] {
  let times = Map([])
  async fn visit(path : String) -> Unit {
    match @fs.kind(path, follow_symlink=false) {
      Directory =>
        for name in @fs.readdir(path, include_hidden=true) {
          if name != "project.private.config.json" {
            visit(join(path, name))
          }
        }
      Regular => times[path] = @fs.mtime(path)
      _ => raise Failure("unexpected dev output: " + path)
    }
  }
  visit(style.dist)
  visit(style.source)
  let app = Path::dirname(style.config).to_string()
  for
    name in [
      "manifest", "expected_set_data", "smoke_checklist", "release_summary", "diagnostics",
    ] {
    visit(join(app, "generated/" + name + ".json"))
  }
  times
}

///|
async fn StyleCheckpoint::valid(self : StyleCheckpoint) -> Bool {
  try self.outputs == style_output_times(self.style) catch {
    _ => false
  }
}

///|
async fn DevSession::remember(
  self : DevSession,
  style : StylesheetBuild,
) -> Unit {
  self.previous = Some({ style, outputs: style_output_times(style), }) catch {
    _ => None
  }
}
