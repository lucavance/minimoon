# Minimoon documentation

This directory contains the active application and maintainer documentation for Minimoon.
The canonical source is the current `lucavance/minimoon` repository.

## Start here

To try existing examples first, [download or clone the repository and import their
committed `dist/` directories](https://github.com/lucavance/minimoon/blob/main/examples/README.md).
No MoonBit, Node or build step is needed for that preview; follow the
[host settings](guides/miniapp_quickstart.md#open-in-wechat-developer-tools).
The [Chinese example index](https://github.com/lucavance/minimoon/blob/main/examples/README.zh-CN.md)
provides the same steps. Technical guides below are in English unless labelled bilingual.

New application authors should begin with the [quickstart](guides/miniapp_quickstart.md):
confirm availability in [project status](https://github.com/lucavance/minimoon/blob/main/docs/project_status.md), install the registry
CLI with `moon install lampclaw/minimoon/cmd/minimoon@0.3.3`,
create an independent Starter, preview it, then change its initial name and
rebuild. Continue with [page authoring](guides/miniapp_authoring_example.md),
[HTTP](guides/http.md), [navigation](guides/native_navigation.md),
[shared state](guides/shared_state.md)
and the optional [UI guide](https://github.com/lucavance/minimoon/blob/main/ui/README.md).
Framework contributors can use the architecture and operations sections below;
the full release workflow is not a first-app prerequisite.

## Sources of truth

| Fact | Canonical source |
| --- | --- |
| Core and UI versions | root `moon.mod` (mirrored in `internal_versions`) and independent `ui/moon.mod` |
| App Contract, runtime ABI, renderer protocol | `internal_versions` |
| JavaScript dependencies | root `package.json` |
| Generated artifact fingerprint and automated status | Each core/UI fixture's `generated/verify_report.json` |
| DevTools version, timestamp, and real-host result | Each fixture's separate local, Git-ignored `generated/devtools.evidence.json` |
| Product direction | [`roadmap.md`](https://github.com/lucavance/minimoon/blob/main/docs/roadmap.md) |

Handwritten documents explain behavior and workflow. They do not copy artifact
fingerprints, DevTools timestamps, or local validation outcomes.

The current engineering checkpoint, constraints, and next-phase priorities are
maintained in
[`project_status.md`](https://github.com/lucavance/minimoon/blob/main/docs/project_status.md).

## Product and architecture

- [`project_status.md`](https://github.com/lucavance/minimoon/blob/main/docs/project_status.md) — current checkpoint and next-phase priorities
- [`positioning.md`](positioning.md) — product boundary and success criterion
- [`mvp.md`](mvp.md) — core 0.3 and UI 0.2 product capability baseline
- [`architecture.md`](architecture.md) — runtime ownership and transaction path
- [`roadmap.md`](https://github.com/lucavance/minimoon/blob/main/docs/roadmap.md) — active and deferred work

## Bilingual code analysis

Chinese and English paragraphs are interleaved in one document so architecture,
source excerpts, and diagrams stay reviewable as a single artifact. This
maintainer suite and its high-resolution assets are source-repository material;
they are intentionally excluded from the core registry archive. Core/UI package
sizes are measured without project-imposed ceilings or reserves.

- [`code-analysis/README.md`](https://github.com/lucavance/minimoon/blob/main/docs/code-analysis/README.md) — current-source reading map and provenance
- [`code-analysis/01-SYSTEM-ARCHITECTURE.md`](https://github.com/lucavance/minimoon/blob/main/docs/code-analysis/01-SYSTEM-ARCHITECTURE.md) — layers, ownership, and event path
- [`code-analysis/02-AUTHORING-MODEL.md`](https://github.com/lucavance/minimoon/blob/main/docs/code-analysis/02-AUTHORING-MODEL.md) — Model/Msg, `Cmd`, `Val`, components, and subscriptions
- [`code-analysis/03-INCREMENTAL-GRAPH-AND-TRANSACTIONS.md`](https://github.com/lucavance/minimoon/blob/main/docs/code-analysis/03-INCREMENTAL-GRAPH-AND-TRANSACTIONS.md) — candidate state, rollback, scopes, and keyed caches
- [`code-analysis/04-RENDERER-AND-DIFF.md`](https://github.com/lucavance/minimoon/blob/main/docs/code-analysis/04-RENDERER-AND-DIFF.md) — normalization, retained subtrees, diff, and revisions
- [`code-analysis/05-RUNTIME-AND-HOST-SCHEDULER.md`](https://github.com/lucavance/minimoon/blob/main/docs/code-analysis/05-RUNTIME-AND-HOST-SCHEDULER.md) — runtime lifecycle, queues, acknowledgement, and protocol
- [`code-analysis/06-BUILD-VERIFY-AND-RELEASE.md`](https://github.com/lucavance/minimoon/blob/main/docs/code-analysis/06-BUILD-VERIFY-AND-RELEASE.md) — contracts, generated artifacts, gates, and evidence
- [`code-analysis/07-SYMBOL-INDEX.md`](https://github.com/lucavance/minimoon/blob/main/docs/code-analysis/07-SYMBOL-INDEX.md) — source-reading and symbol index
- [`code-analysis/08-RISKS-TESTING-AND-PERFORMANCE.md`](https://github.com/lucavance/minimoon/blob/main/docs/code-analysis/08-RISKS-TESTING-AND-PERFORMANCE.md) — coverage, stress, measurements, and open risks
- [`code-analysis/assets/diagrams/README.md`](https://github.com/lucavance/minimoon/blob/main/docs/code-analysis/assets/diagrams/README.md) — 21 reproducible SVG, 3× PNG, and Mermaid sources

## Guides

- [`guides/native_navigation.md`](guides/native_navigation.md) — native tabs, layout metrics and build-only PNG assets
- [`guides/shared_state.md`](guides/shared_state.md) — optional App ownership, typed projections and acceptance / 应用级共享状态
- [`guides/miniapp_quickstart.md`](guides/miniapp_quickstart.md)
- [`guides/miniapp_authoring_example.md`](guides/miniapp_authoring_example.md)
- [`guides/api_ergonomics.md`](guides/api_ergonomics.md)
- [`guides/http.md`](guides/http.md) — typed HTTP response decoding and status policy
- [`guides/resource_state_design.md`](guides/resource_state_design.md)
- [`guides/subscription_scope.md`](guides/subscription_scope.md)
- [`guides/testing_and_components.md`](guides/testing_and_components.md)
- [`guides/keyed_children_diff.md`](guides/keyed_children_diff.md)

## Reference

- [`reference/compile_model.md`](https://github.com/lucavance/minimoon/blob/main/docs/reference/compile_model.md)
- [`reference/miniapp_renderer.md`](https://github.com/lucavance/minimoon/blob/main/docs/reference/miniapp_renderer.md)
- [`reference/renderer_protocol.md`](https://github.com/lucavance/minimoon/blob/main/docs/reference/renderer_protocol.md)
- [`reference/miniapp_host_capabilities.md`](reference/miniapp_host_capabilities.md)
- [`reference/miniapp_fixture_matrix.md`](reference/miniapp_fixture_matrix.md)
- [`reference/moonbit_ownership.md`](https://github.com/lucavance/minimoon/blob/main/docs/reference/moonbit_ownership.md)
- [`reference/performance_baseline.md`](https://github.com/lucavance/minimoon/blob/main/docs/reference/performance_baseline.md)
- [`reference/compatibility_and_upgrades.md`](reference/compatibility_and_upgrades.md)
- [`reference/rabbita_and_rui_audit.md`](https://github.com/lucavance/minimoon/blob/main/docs/reference/rabbita_and_rui_audit.md) — historical RUI comparison and 2026-09-12 upstream follow-up with provenance, interface checks and regression scope
- [UI guide](https://github.com/lucavance/minimoon/blob/main/ui/README.mbt.md), [changelog](https://github.com/lucavance/minimoon/blob/main/ui/CHANGELOG.md), [migration map](https://github.com/lucavance/minimoon/blob/main/ui/docs/migration.md), and [six-page showcase](https://github.com/lucavance/minimoon/blob/main/ui/examples/showcase/README.md)

## Operations

- [`operations/miniapp_devtools_validation.md`](operations/miniapp_devtools_validation.md)
- [`operations/miniapp_javascript_compatibility.md`](operations/miniapp_javascript_compatibility.md)
- [repository release workflow](https://github.com/lucavance/minimoon/blob/main/docs/operations/release_candidate_handoff.md)
- [dogfood operation](https://github.com/lucavance/minimoon/blob/main/docs/operations/dogfood.md)

Durable third-party attribution remains in `THIRD_PARTY_NOTICES.md` and the
adapted source files.

[比赛演示、基准与交互回放](https://github.com/lucavance/minimoon/blob/main/docs/competition/README.md)
