///|
async test "runtime global audit permits compiler abort diagnostics and rejects console escapes" {
  let (code, stdout, stderr) = @toolchain.collect_output(
    "vp",
    @toolchain.bun_args(["--eval", javascript_audit_source()]),
  )
  assert_eq(code, 0, msg=stdout.text() + stderr.text())
}

///|
test "registry package allowlist accepts only maintained publication roots" {
  for
    path in [
      "moon.mod", "docs/README.md", "docs/guides/miniapp_quickstart.md", "docs/operations/miniapp_devtools_validation.md",
      "docs/operations/miniapp_javascript_compatibility.md", "src/README.mbt.md",
      "docs/reference/upstream_facts.json", "docs/release_facts.json", "src/authoring_core.mbt",
      "src/form/form.mbt", "src/pkg.generated.mbti", "src/cmd/minimoon/moon.pkg",
      "src/components/styles/minimal_v1.mbt", "src/internal_host_js/host_bridge.mbt",
      "src/testing/testing.mbt", "src/resources/resources.mbt",
    ] {
    assert_true(registry_package_path_allowed(path))
  }
}

///|
test "registry package allowlist rejects unreviewed roots and packages" {
  for
    path in [
      "AGENTS.md", "package.json", "new-root.md", "docs/project_status.md", "docs/reference/performance_baseline.md",
      "docs/reference/new_reference.md", "docs/code-analysis/README.md", "examples/app/dist/app.js",
      "docs/operations/release_candidate_handoff.md", "docs/operations/dogfood.md",
      "scripts/new_adapter.mjs", "src/new_package/moon.pkg", "src/cmd/minimoon_check/main.mbt",
      "src/components/new_test.mbt", "src/runtime_core/new_wbtest.mbt", "src/testing/new_bench.mbt",
      "src/testing/fixture.json", "src/tooling_miniapp/nested/source.mbt",
    ] {
    assert_false(registry_package_path_allowed(path))
  }
}

///|
test "registry package listing parser isolates archive members" {
  let paths = registry_package_paths(
    (
      #|Running moon check ...
      #|Check passed
      #|moon.mod
      #|docs/README.md
      #|src/pkg.generated.mbti
      #|Package to /tmp/lampclaw-minimoon-0.1.0.zip
      #|
    ),
  )
  assert_eq(paths, ["moon.mod", "docs/README.md", "src/pkg.generated.mbti"])
}

///|
test "UI archive accepts source packages and notices but excludes fixtures and scripts" {
  for
    path in [
      "moon.mod", "LICENSE", "THIRD_PARTY_NOTICES.md", "README.mbt.md", "README.md",
      "CHANGELOG.md", "src/pkg.generated.mbti", "src/resources/resources.mbt", "src/headless/moon.pkg",
      "src/markdown/moon.pkg", "src/markdown/markdown.mbt", "src/markdown/pkg.generated.mbti",
      "src/markdown/README.mbt.md",
    ] {
    assert_true(ui_registry_path_allowed(path))
  }
  for
    path in [
      "docs/migration.md", "examples/gallery/moon.mod", "src/test_test.mbt", "src/feature_wbtest.mbt",
      "src/adapter.js", "src/private.json", "package.json", ".env", "src/unreviewed/moon.pkg",
      "src/../private.mbt", "src/theme/nested/new.mbt", "src/markdown/markdown_test.mbt",
      "src/markdown/parser.js", "src/markdown/nested/source.mbt", "src/markdown/new-guide.md",
    ] {
    assert_false(ui_registry_path_allowed(path))
  }
}
