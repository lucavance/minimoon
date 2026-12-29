# Minimoon UI changelog

This independently versioned module is `lampclaw/minimoon_ui`. Its version is
defined by `moon.mod`; it does not use Git version tags. Registry availability
is recorded in the repository's
[project status](https://github.com/lucavance/minimoon/blob/main/docs/project_status.md).

## [0.2.1] (candidate)

- Require core `0.4.1` and version the native resource bundle at `0.2.1`.
  Align source builds with MoonBit RC3, Node `>=26.15.1` and Bun `1.5.0`.
- Upgrade the optional Markdown parser to cmark `0.4.20`. It uses unicode
  `0.7.1` and `moonx` for entity generation. Remove the old direct ucd pin.
  The published UI `0.2.0` archive still declares core `0.3.0`.

## [0.2.0] — candidate

- Require core `lampclaw/minimoon@0.3.0` and renderer protocol 9.
- Default to the native Nova recipe; retain `theme(preset=VegaV1)` and existing
  token fields/custom overrides. Use resource ID `lampclaw/minimoon_ui/native-v2`.
- Add optional `/markdown`, pinned to cmark `0.4.12`, with native inline flow,
  tables, tasks, strikethrough, footnotes, callback links/anchors and custom
  heading/code renderers. HTML is text; math/Mermaid remain source.
- Add opt-in `swipe_area` to both Drawer builders, capturing only the exterior
  edge of an open panel. Preserve default behavior with `swipe_area=0`.
- Add the complete pinned RUI 0.3.6 consumer API inventory (655 symbols),
  offline validation and showcase acceptance probes. Host validation is pending.

<!-- minimoon:historical:start -->
## [0.1.5]

- Declare core `lampclaw/minimoon@0.2.7` and version the native resource bundle
  at `0.1.5`, preserving the public component API.
- Require `moon 0.1.20261012` / `moonc 0.10.15`; migrate deprecated iterator
  counting and JSON conversion in tests and synchronize the core toolchain.
- Prepare an independently checked local candidate archive and refresh the
  six-page showcase; changed bytes require new exact-fingerprint host evidence.

## [0.1.4]

- Declare core `lampclaw/minimoon@0.2.6` and version the native resource bundle
  at `0.1.4`. Keep the public component API and synchronize the reviewed
  JavaScript toolchain guidance with core.

## [0.1.3]

- Declare core `lampclaw/minimoon@0.2.5` and version the native resource bundle
  at `0.1.3`. The public component API is unchanged.

## [0.1.2]

- Ignore Slider touch cancellation from unrelated pointers. Active-pointer
  cancellation and page hiding still restore the initial value, and canceled
  gestures reject late measurement results.
- Declare core `lampclaw/minimoon@0.2.4` and version the native resource bundle
  at `0.1.2`. The public component API is unchanged.

## [0.1.1] - 2026-09-21

### Changed

- Declare core `lampclaw/minimoon@0.2.2` and advance the native resource bundle
  version to `0.1.1`. Keep the existing components and additive public API baseline.
- Require `moon 0.1.20260920` / `moonc v0.10.14`; qualify cross-package test
  references and explicitly publish derived trait methods needed to preserve
  the existing API on the new compiler.
- Synchronize installation, upgrade, resource and isolated-package guidance
  with the matching core CLI and the new dependency/toolchain baseline.

### Validation and publication

- Check native/JS behavior, API snapshots, resources, archive consumers and the
  regenerated six-page showcase together with the core candidate.
- This pair is authorized for publication after both CI jobs pass without
  waiting for a new Skyline host pass. Candidate reports keep `release: false`
  and Developer Tools `pending`; actual host evidence remains separate and
  fingerprint-bound. This exception does not change `verify --release`.

## [0.1.0] - 2026-09-09

### Added

- Pure controlled `input`/`textarea`, explicit `input_stateful`/
  `textarea_stateful` convenience, and reactive application-owned `text_field`.
  The former overlapping `*_controlled` functions are removed in this candidate.

- Native, touch-first adaptations of all 64 RUI component families plus Form
  and Theme, using public Minimoon `Node`, `Val`, `Cmd` and page ownership.
- Default components, headless algorithms, typed Light/Dark and Ltr/Rtl themes,
  and build-only Vega WXSS/SVG resource packages.
- Controlled state, self-owned convenience builders, reactive content slots,
  page-owned layers, notifications and disposal-safe delayed interactions.
- Independent six-page showcase, native/JS behavior tests, API snapshots,
  coverage, resource, archive-consumer and dual-fixture CI handoff checks.

### Compatibility and provenance

- Declares `lampclaw/minimoon@0.2.0`; App Contract v11, runtime ABI v13 and
  renderer protocol v8 artifacts must be rebuilt as one set.
- References RUI 0.1.1 / Rabbita 0.15.6 at commit
  `b1291945fd0201a0b5b39513b88585d6122db7bc`; MIT and visual-recipe notices are
  retained. Rabbita's browser runtime is not a dependency.
- Controlled input authoring also references RUI 0.1.2 at
  `eccae7507360aec8465469bafb7fb4da5b260a2a`; this does not replace the scoped
  0.1.1 migration inventory or imply upstream publication.
- The [migration map](https://github.com/lucavance/minimoon/blob/main/ui/docs/migration.md)
  covers 428 functions and 89 types, distinguishing adaptation, consolidation
  and native substitution. It does not promise browser API or pixel parity.
- Carousel uses fixed native swiper slides; keyboard hints are display-only;
  MessageScroller uses keyed height-delta anchoring and explicit content
  revisions. Form validation and custom-widget values remain application-owned.
- Resources are selected by shared groups, not per-component CSS tree shaking.
  Existing core optional components and minimal themes remain independent.
- A release requires separate, exact-fingerprint Skyline acceptance for the
  core fixture and UI showcase. Automated candidate checks are not host evidence.

<!-- minimoon:historical:end -->
