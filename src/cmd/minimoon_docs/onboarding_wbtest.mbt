///|
async test "published CLI instructions reject matching stale guides and stale version output" {
  let root = @fs.tmpdir(prefix="minimoon-onboarding")
  defer cleanup_diagram_temporary(root)
  let status =
    #|## Current published package availability
    #|
    #|Install `moon install lampclaw/minimoon/cmd/minimoon@0.4.1`.
    #|
    #|## Historical
    #|
    #|Install `moon install lampclaw/minimoon/cmd/minimoon@0.4.0`.
  write(join(root, "docs/project_status.md"), status)
  write(
    join(root, "docs/release_facts.json"),
    "{\"sourceCore\":\"0.5.0\",\"sourceUi\":\"0.3.0\",\"sourceUiCore\":\"0.5.0\",\"publishedUiCore\":\"0.4.1\",\"publishedCli\":\"0.4.2\"}",
  )
  write(join(root, "moon.mod"), "version = \"0.5.0\"\n")
  write(
    join(root, "ui/moon.mod"),
    "version = \"0.3.0\"\nimport { \"lampclaw/minimoon@0.5.0\" }\n",
  )
  let template = "intro\n<!-- minimoon:onboarding:start -->\n<!-- minimoon:onboarding:end -->\nend\n"
  let stale = render_onboarding("fixture", template, "0.4.0")
  for
    path in [
      "README.mbt.md", "README.md", "README.zh-CN.mbt.md", "README.zh-CN.md", "docs/guides/miniapp_quickstart.md",
    ] {
    write(join(root, path), stale)
  }
  let stale_result = Ok(onboarding_docs(root, check=true)) catch {
    err => Err(err)
  }
  assert_true(
    stale_result is Err(err) &&
    err.to_string().contains("vp run docs:onboarding"),
  )
  onboarding_docs(root, check=false)
  onboarding_docs(root, check=true)
  let path = join(root, "README.zh-CN.mbt.md")
  let current = @fs.read_file(path).text()
  assert_true(
    current.contains(
      "minimoon@0.4.2\nminimoon --version\n# minimoon 0.4.2 (...)",
    ),
  )
  write(path, current.replace(old="# minimoon 0.4.2", new="# minimoon 0.4.0"))
  let output_result = Ok(onboarding_docs(root, check=true)) catch {
    err => Err(err)
  }
  assert_true(
    output_result is Err(err) && err.to_string().contains("README.zh-CN.mbt.md"),
  )
}
