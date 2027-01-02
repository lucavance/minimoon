///|
#derive(Debug)
enum EmbeddedExtraction {
  AllLiterals
  RawLiterals
  ExceptLiterals(Array[String])
  SelectedLiterals(Bool, Array[(String, Int32)])
  Excluded
}

///|
#derive(Debug)
struct EmbeddedInventoryEntry {
  file : String
  declaration : String
  category : String
  extraction : EmbeddedExtraction
  reason : String
  ignored_literals : Array[(String, Int32)]
}

///|
fn embedded_entry(
  file : String,
  declaration : String,
  category : String,
  extraction : EmbeddedExtraction,
  reason~ : String = "",
  ignored_literals~ : Array[(String, Int32)] = [],
) -> EmbeddedInventoryEntry {
  { file, declaration, category, extraction, reason, ignored_literals, }
}

///|
fn embedded_inventory(
  sources : Array[(String, String)],
) -> Array[EmbeddedInventoryEntry] {
  let entries : Array[EmbeddedInventoryEntry] = []
  fn add(file, name, category, extraction) {
    entries.push(embedded_entry(file, name, category, extraction))
  }
  fn exclude(file, name, reason) {
    entries.push(embedded_entry(file, name, "excluded", Excluded, reason~))
  }
  let inline_test = "src/internal_host_js/inline_wbtest.mbt"
  let competition = "src/cmd/minimoon_check/competition.mbt"
  if sources.any(source => source.0 == competition) {
    add(
      competition,
      "fn:competition_replays",
      "validation",
      SelectedLiterals(false, [("App({})", 1)]),
    )
    exclude(
      competition, "fn:packaged_replay_gate", "MoonBit source edits and a JSON replay scenario",
    )
  }
  if sources.any(source => source.0 == inline_test) {
    add(inline_test, "extern:test_inline_protocol", "test", RawLiterals)
  }
  // New files can be absent from tracked-only metrics during development.
  // Each selected declaration still has an exact, audited classification.
  for
    entry in [
      (
        "src/cmd/minimoon_check/api_json_alias.mbt", "fn:api_json_alias", "MoonBit interface tokens and import metadata, not JavaScript",
      ),
      (
        "src/cmd/minimoon_check/api_compiler_representation_wbtest.mbt", "test:API comparison preserves derives across compiler syntax and ordering",
        "MoonBit interface representation fixtures, not JavaScript",
      ),
      (
        "src/cmd/minimoon_check/api_compiler_representation_wbtest.mbt", "test:API comparison qualifies only the actual core JSON aliases",
        "MoonBit interface representation fixtures, not JavaScript",
      ),
      (
        "src/cmd/minimoon_check/api_compiler_representation_wbtest.mbt", "test:API JSON normalization preserves strings names and qualified methods",
        "MoonBit interface representation fixtures, not JavaScript",
      ),
      (
        "src/cmd/minimoon_check/performance_consumers.mbt", "fn:performance_consumers",
        "MoonBit performance consumer source and package metadata, not JavaScript",
      ),
      (
        "src/cmd/minimoon/add.mbt", "fn:page_source", "Generated MoonBit page source",
      ),
      (
        "src/cmd/minimoon/replay.mbt", "fn:run_replay", "Forwards the inventoried replay program to managed Bun",
      ),
      (
        "src/cmd/minimoon/upgrade.mbt", "fn:upgrade_module", "TOML dependency token matching",
      ),
      (
        "src/cmd/minimoon_check/dev_regression.mbt", "fn:dev_regression_gate", "Generated artifact names used in watcher checks",
      ),
      (
        "src/cmd/minimoon_docs/onboarding.mbt", "fn:render_onboarding", "Markdown installation example with shell commands",
      ),
      (
        "src/cmd/minimoon_docs/onboarding_wbtest.mbt", "test:published CLI instructions reject matching stale guides and stale version output",
        "Markdown release record and installation examples",
      ),
      (
        "src/tooling_minimoon_build/build.mbt", "fn:compile_styles", "Runs the separately inventoried Tailwind adapter",
      ),
      ("ui/src/resources/nova.mbt", "fn:nova_rules", "WXSS"),
      ("ui/src/resources/markdown.mbt", "fn:markdown_rules", "WXSS"),
      (
        "ui/examples/showcase/src/pages/foundation/markdown_sample.mbt", "fn:markdown_sample",
        "Markdown reading fixture; HTML and Mermaid are displayed as source",
      ),
      (
        "ui/src/markdown/markdown_test.mbt", "test:CommonMark and extensions render native text images tables and tasks",
        "Markdown parser fixture; HTML is text, not executable JavaScript",
      ),
    ] {
    if sources.any(source => source.0 == entry.0) {
      exclude(entry.0, entry.1, entry.2)
    }
  }
  for
    entry in [
      ("src/authoring_app_driver.mbt", "capture_app_wake", "production"),
      ("src/authoring_shared_wake.mbt", "capture_shared_wake", "production"),
      (
        "src/internal_host_js/host_layout_wbtest.mbt", "run_layout_host_test", "test",
      ),
      (
        "src/internal_host_js/host_input_wbtest.mbt", "run_input_patch_test", "test",
      ),
      (
        "src/renderer_miniapp/page_program_25_runtime_support.mbt", "capture_runtime_wake_v12",
        "production",
      ),
      (
        "examples/miniapp_draft_workbench/src/pages/runtime_lab/page.mbt", "resume_probe_after",
        "example",
      ),
      (
        "src/renderer_miniapp/page_program_test.mbt", "install_runtime_wake_v12_for_test",
        "test",
      ),
      (
        "src/renderer_miniapp/page_program_test.mbt", "clear_runtime_wake_v12_for_test",
        "test",
      ),
    ] {
    add(entry.0, "extern:" + entry.1, entry.2, RawLiterals)
  }
  for
    entry in [
      ("application_bridge.mbt", "application_host_bridge", "production"),
      ("host_effects.mbt", "host_effect_invoker", "production"),
      ("replay.mbt", "replay_source", "tooling"),
      ("host_layout.mbt", "host_layout_reader", "production"),
      ("protocol_bridge.mbt", "shared_protocol_bridge", "production"),
      (
        "validation_application.mbt", "validation_application_boot", "validation",
      ),
    ] {
    add(
      "src/internal_host_js/" + entry.0,
      "fn:" + entry.1,
      entry.2,
      RawLiterals,
    )
  }
  add(
    "src/internal_host_js/host_bridge.mbt",
    "fn:shared_host_bridge",
    "production",
    SelectedLiterals(true, [
      ("if (previousSharedWake", 1),
      (", invokeMinimoonEffect", 1),
    ]),
  )
  for name in ["host_smoke_source", "verify_preload_source"] {
    add(
      "src/internal_host_js/validation_sources.mbt",
      "fn:" + name,
      "validation",
      AllLiterals,
    )
  }
  for
    entry in [
      ("native_reference.mbt", "native_reference_page"),
      ("application_smoke.mbt", "application_host_smoke_source"),
      ("docs_validation.mbt", "docs_check_source"),
      ("http_probe.mbt", "http_probe_source"),
      ("validation_sources.mbt", "scheduler_host_smoke_source"),
      ("validation_sources.mbt", "dynamic_app_host_smoke_source"),
      ("validation_sources.mbt", "navigation_host_smoke_source"),
      ("validation_sources.mbt", "bridge_benchmark_source"),
    ] {
    add(
      "src/internal_host_validation/" + entry.0,
      "fn:" + entry.1,
      "validation",
      RawLiterals,
    )
  }
  add(
    "src/internal_host_js/validation_tabs.mbt",
    "fn:native_tab_host_source",
    "validation",
    SelectedLiterals(true, [
      ("const routes = ", 1),
      ("\nconst tabRoutes = ", 1),
      ("\nconst dist = ", 1),
      ("\nconst abi = ", 1),
    ]),
  )
  add(
    "src/internal_host_validation/tab_navigation.mbt",
    "fn:tab_navigation_host_source",
    "validation",
    SelectedLiterals(true, [
      ("const hostSource = ", 1),
      ("\nconst protocolSource = ", 1),
    ]),
  )
  add(
    "src/cmd/minimoon_check/ci_handoff.mbt",
    "fn:ci_handoff_check_source",
    "validation",
    RawLiterals,
  )
  add(
    "src/cmd/minimoon_check/generator.mbt",
    "fn:javascript_audit_source",
    "validation",
    RawLiterals,
  )
  add(
    "src/cmd/minimoon_check/temporary_wbtest.mbt",
    "test:supervisor cleans success failure crash and launch error without following symlinks",
    "test",
    RawLiterals,
  )
  let toolchain_tests = "src/internal_toolchain/toolchain_wbtest.mbt"
  let renderer_supervisor = "src/cmd/minimoon_docs/renderer_supervisor.mbt"
  if sources.any(source => source.0 == renderer_supervisor) {
    add(
      renderer_supervisor,
      "fn:renderer_supervisor_source",
      "tooling",
      RawLiterals,
    )
    exclude(
      renderer_supervisor, "fn:collect_renderer_output", "forwards renderer_supervisor_source without additional JavaScript literals",
    )
  }
  let renderer_tests = "src/cmd/minimoon_docs/renderer_supervisor_wbtest.mbt"
  if sources.any(source => source.0 == renderer_tests) {
    for name in ["resident_renderer_source", "assert_renderer_tree_stopped"] {
      add(renderer_tests, "fn:" + name, "test", RawLiterals)
    }
    add(
      renderer_tests,
      "test:renderer launch preserves literal arguments stdout stderr and exit status",
      "test",
      SelectedLiterals(false, [("process.stdout.write", 1)]),
    )
    for
      name in [
        "cancelling renderer launch terminates signal-resistant descendants", "renderer launch cleans descendants after the package runner exits first",
      ] {
      exclude(
        renderer_tests,
        "test:" + name,
        "forwards inventoried renderer test sources and checks process cleanup",
      )
    }
  }
  if sources.any(source => source.0 == toolchain_tests) {
    for
      entry in [
        (
          "vp preserves Bun version cwd environment and literal arguments without a package manifest",
          RawLiterals,
        ),
        (
          "vp preserves backend stdout stderr and nonzero exit status",
          SelectedLiterals(false, [("process.stdout.write", 1)]),
        ),
        (
          "unmanaged Bun is rejected before the backend command starts",
          SelectedLiterals(false, [("require('node:fs')", 1)]),
        ),
        (
          "cancelling vp execution terminates the resident Bun backend",
          SelectedLiterals(true, [
            ("try { process.kill(", 1),
            (", 0); process.stdout.write", 1),
          ]),
        ),
      ] {
      add(toolchain_tests, "test:" + entry.0, "test", entry.1)
    }
  }
  let verify_tests = "src/tooling_minimoon_verify/layout_timeout_wbtest.mbt"
  if sources.any(source => source.0 == verify_tests) {
    exclude(
      verify_tests, "test:custom output fingerprint excludes only its local private config",
      "synthetic fingerprint file data, not executable JavaScript",
    )
    add(
      verify_tests,
      "test:verification timeout cancels the resident managed Bun process",
      "test",
      SelectedLiterals(false, [
        ("require('node:fs')", 1),
        ("try { process.kill(", 1),
        (", 0); process.exitCode", 1),
      ]),
    )
  }
  let smoke_tests = "src/tooling_minimoon_verify/smoke_cleanup_wbtest.mbt"
  if sources.any(source => source.0 == smoke_tests) {
    add(
      smoke_tests,
      "test:host smoke drains Hide and cleans every App on success or failure",
      "test",
      SelectedLiterals(true, [
        ("const log = ", 1),
        (", ", 2),
        (" + ':' + value", 1),
        ("const mode = ", 1),
        ("\n", 1),
        ("module.exports = {}", 1),
        ("exports.minimoon_runtime_progress_effect", 1),
        ("App({ onHide()", 1),
        ("require('./minimoon.app.js')", 1),
      ]),
    )
  }
  let verification_gate = "src/cmd/minimoon_check/verification_regression.mbt"
  if sources.any(source => source.0 == verification_gate) {
    exclude(
      verification_gate, "fn:verification_regression_gate", "MoonBit App consumer source and CLI invocations, no JavaScript implementation",
    )
  }
  let toolchain_policy_tests = "src/cmd/minimoon_check/toolchain_policy_wbtest.mbt"
  if sources.any(source => source.0 == toolchain_policy_tests) {
    exclude(
      toolchain_policy_tests, "test:vp policy allows backend arguments metadata and source fixtures",
      "MoonBit invocation and metadata source fixtures, not executable JavaScript",
    )
  }
  add(
    "src/tooling_miniapp/artifacts.mbt",
    "fn:initial_tree_bridge",
    "production",
    AllLiterals,
  )
  add(
    "src/tooling_miniapp/artifacts.mbt",
    "fn:page_bridge",
    "production",
    ExceptLiterals(["id", "capabilities"]),
  )
  add(
    "src/tooling_miniapp/compilation.mbt",
    "fn:miniapp_text_encoder_prelude",
    "production",
    AllLiterals,
  )
  entries.push(
    embedded_entry(
      "src/tooling_miniapp/compilation.mbt",
      "fn:miniapp_compatible_javascript",
      "production",
      SelectedLiterals(false, [
        ("(globalThis.crypto&&", 1),
        ("__mmTextEncoder", 2),
      ]),
      ignored_literals=[("globalThis.crypto?.getRandomValues", 2)],
      reason="replacement literals only; old-pattern and postcondition strings are not emitted",
    ),
  )
  add(
    "src/tooling_miniapp/generator.mbt",
    "fn:generate_prepared",
    "production",
    SelectedLiterals(false, [
      ("require(\"./minimoon.app.js\")", 1),
      ("App({})", 1),
    ]),
  )
  add(
    "src/tooling_miniapp/generator_wbtest.mbt",
    "test:MiniApp TextEncoder fallback emits standard UTF-8 bytes",
    "test",
    SelectedLiterals(true, [("globalThis.TextEncoder = undefined", 1)]),
  )
  for
    entry in [
      ("src/cmd/minimoon/support.mbt", "fn:usage", "CLI usage text"),
      (
        "src/cmd/minimoon_check/api_wbtest.mbt", "test:optional API policy permits complete additive declaration blocks",
        "MoonBit interface fixture",
      ),
      (
        "src/cmd/minimoon_check/generator_wbtest.mbt", "test:registry package listing parser isolates archive members",
        "archive listing fixture",
      ),
      (
        "src/cmd/minimoon_check/static_quality_wbtest.mbt", "test:JS extern signature boundary rejects mutable and readonly arrays",
        "MoonBit declaration fixtures, not executable externs",
      ),
      (
        "src/cmd/minimoon_check/ui_distribution.mbt", "fn:ui_distribution_package_gate",
        "MoonBit consumer source",
      ),
      (
        "src/tooling_miniapp/component_theme.mbt", "fn:component_theme_css", "CSS",
      ),
      (
        "src/tooling_miniapp/generator_wbtest.mbt", "test:config diagnostics report duplicate keys and missing packages without touching dist",
        "JSON configuration fixture",
      ),
      (
        "src/tooling_minimoon_build/build.mbt", "fn:adapter_source", "exact mirror of the separately counted standalone Tailwind adapter",
      ),
      (
        "src/tooling_minimoon_verify/verify_wbtest.mbt", "fn:write_fingerprint_fixture",
        "synthetic fingerprint files, not executable host implementation",
      ),
      ("ui/src/resources/attachment_rules.mbt", "fn:attachment_rules", "WXSS"),
      ("ui/src/resources/extra_rules.mbt", "fn:extra_rules", "WXSS"),
      ("ui/src/resources/resources.mbt", "fn:base_rules", "WXSS"),
      ("ui/src/resources/resources.mbt", "fn:foundation_rules", "WXSS"),
      ("ui/src/resources/resources.mbt", "fn:form_rules", "WXSS"),
      (
        "examples/miniapp_draft_workbench/src/resources/resources.mbt", "fn:stylesheet",
        "WXSS",
      ),
    ] {
    exclude(entry.0, entry.1, entry.2)
  }
  embedded_fixture_inventory(entries)
  embedded_forwarding_inventory(entries)
  // These are precise declarations, not a blanket test-directory exclusion.
  // During development newly added metrics files may be absent from the
  // default tracked-only input; --include-untracked includes and audits them.
  for
    entry in [
      ("inventory.mbt", "fn:embedded_inventory"),
      ("inventory_fixtures.mbt", "fn:embedded_fixture_inventory"),
      ("embedded_candidates.mbt", "fn:embedded_script_candidate"),
      ("embedded_candidates.mbt", "fn:embedded_execution_candidate"),
    ] {
    let file = "src/cmd/minimoon_metrics/" + entry.0
    if sources.any(source => source.0 == file) {
      exclude(file, entry.1, "metrics classification metadata")
    }
  }
  embedded_own_test_inventory(entries, sources)
  entries
}
