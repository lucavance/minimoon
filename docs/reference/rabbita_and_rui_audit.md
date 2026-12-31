# Rabbita and RUI reference audit

The latest reference-only review is the [2026-12-31 follow-up](#2026-12-31-follow-up).
It compares the current upstream source without changing Minimoon's adapted
runtime or UI package dependency graph.

The [2026-09-12 follow-up](#2026-09-12-follow-up) records the subsequent upstream
review and local regression scope. Original source attribution stays pinned.

The original assessment before the dated follow-up describes core0.1.1, not
current UI completion. Core0.2 and the independent UI migration supersede the
old subset roadmap. See the [current capability map](https://github.com/lucavance/minimoon/blob/main/ui/docs/migration.md).
Chart is a presentation container/legend/tooltip API, not a chart engine; Kbd
is a presentation component and does not require keyboard event support.

Reviewed on 2026-09-07 against Minimoon `030b93a` (0.1.1). This historical
reference and migration-gap assessment accompanied a dependency-only refresh.
The subsequently approved full migration is recorded in the
[roadmap](../roadmap.md#core-02-and-independent-ui-01) and current UI map above;
the tables below must not be read as current unimplemented work.

## Compared sources and provenance

| Source | Pinned reference | Relationship to Minimoon |
| --- | --- | --- |
| Rabbita 0.13.1 | [`6392a57a1401257adaa1eb74fc44397a21daaa04`](https://github.com/moonbit-community/rabbita/tree/6392a57a1401257adaa1eb74fc44397a21daaa04) | Original adapted Duplix and slotmap source |
| Rabbita private erased-value wrapper | [`b6cbf52902574f56895c218a43ee072dbf758f39`](https://github.com/moonbit-community/rabbita/tree/b6cbf52902574f56895c218a43ee072dbf758f39) | Original review point for `internal_any` |
| Rabbita 0.15.6 | [`b1291945fd0201a0b5b39513b88585d6122db7bc`](https://github.com/moonbit-community/rabbita/tree/b1291945fd0201a0b5b39513b88585d6122db7bc), tag `rabbita-v0.15.6` | Latest release comparison point for this audit |
| RUI 0.1.1 (`Yoorkin/rui`) | [Module within the same Rabbita tree](https://github.com/moonbit-community/rabbita/blob/b1291945fd0201a0b5b39513b88585d6122db7bc/rui/moon.mod) | Component design and capability comparison only |

Rabbita and RUI are not declared dependencies in Minimoon's `moon.mod`.
Updating the comparison point does not update the source attribution pins in
[THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md). The existing adapted
Rabbita source is Apache-2.0; Minimoon owns its subsequent changes.

RUI is separately MIT-licensed and experimental. Its
[notices](https://github.com/moonbit-community/rabbita/blob/b1291945fd0201a0b5b39513b88585d6122db7bc/rui/THIRD_PARTY_NOTICES.md)
attribute visual recipes and public conventions to shadcn/ui Vega and calendar
focus behavior to React DayPicker. The original audit imported none of those
sources or recipes. The later UI adaptation records its exact revision,
capability mapping and retained notices separately in
[UI provenance](https://github.com/lucavance/minimoon/blob/main/ui/THIRD_PARTY_NOTICES.md).
Component-name overlap alone is not evidence that source was copied.

The comparison uses upstream source and generated interfaces, Minimoon's root
and optional-package interfaces, behavior tests, and its real-host checklist.
It does not claim browser/MiniApp visual parity or a fresh real-host pass.

## Rabbita: adopted, extended, and outstanding

| Capability or upstream change | Current Minimoon assessment | Decision |
| --- | --- | --- |
| Incremental Duplix graph and generational slotmap | Adapted source lives in `internal_duplix` and `internal_slotmap` | Preserve provenance; review future fixes against local transaction semantics |
| Private erased values | `internal_any` supports graph-owned, generation-checked message storage | Already adapted; keep the erasure boundary private |
| `(Val, Emit)` and model-first state updates | Root state/page constructors use this authoring shape | Conceptual influence already reflected in the public API |
| Scope identity and cleanup | Upstream added the `ScopeId` wrapper/scoped cleanup after the original baseline; Minimoon has page-owned `RootScope`, rollback, visibility, and disposal | No missing drop-in migration; retain the local ownership model |
| Retained subscription tagger refresh | Accepted renders refresh messages while retaining one host timer per key/interval | Already covered by the retained-host-subscription regression test |
| Keyed child position and focus preservation | Normalized keyed move/LIS behavior is tested; the DevTools checklist covers focused reorder | Already addressed for MiniApp; DOM implementation is not portable |
| Generic command extensions and `EffectKind` scheduling | Minimoon exposes opaque `Cmd` and typed MiniApp capabilities with a fixed ordered scheduler | Intentionally absent; require a concrete host capability before expanding the boundary |
| Generic HTML/SVG/DOM/JavaScript facade and extracted web VDOM | Minimoon owns its normalized MiniApp tree, protocol, renderer, and CommonJS host | Outside the product target |
| Browser history, global browser subscriptions, browser HTTP/WebSocket/clipboard/dialog adapters | Page lifecycle, navigation, subscriptions, and declared `wx.*` commands are the local equivalents where supported | Do not import browser adapters; evaluate additional MiniApp capabilities individually |
| Native web rendering, SSR, hydration, full-stack server, Warren and Vite integration | No matching MiniApp deployment requirement | Outside the product target |

The local graph is a maintained adaptation, not a vendored subtree that can
be replaced with the latest Rabbita directory. In particular, global upstream
scope storage cannot substitute for page ownership and transactional rollback.
The relevant subscription regression is in
`src/renderer_miniapp/page_program_test.mbt`; focused keyed moves are covered by
the [real-host checklist](../operations/miniapp_devtools_validation.md).

## RUI: complete showcase mapping

The pinned [showcase registry](https://github.com/moonbit-community/rabbita/blob/b1291945fd0201a0b5b39513b88585d6122db7bc/website/homepage/components/showcase_registry.mbt)
contains 64 entries. Six have a direct conceptual equivalent in Minimoon's
optional components. The other 58 lack exact optional-component parity; this
does not mean that all 58 are absent user capabilities or useful migration
targets.

The historical classification was 6 Covered, 12 Native/partial, 19 Gap, 20 Recipe,
and 7 Browser entries. Only the behavior gaps and demonstrated reuse needs
feed component planning; the 58 non-equivalent entries are not a migration
quota.

Statuses below describe the audited core 0.1.1 capability, not current UI
completion or source provenance:

- **Covered**: an existing optional component serves the same core purpose;
  browser behavior and API parity are not implied.
- **Native/partial**: root MiniApp controls or commands cover a useful subset.
- **Gap**: reusable behavior is absent and can enter the next-iteration backlog.
- **Recipe**: primarily application composition or styling with current nodes.
- **Browser**: the upstream interaction needs a separate MiniApp design before
  it could be useful.

| RUI showcase entry | Status | Minimoon counterpart or remaining work |
| --- | --- | --- |
| Accordion | Covered | Single/multiple Accordion, controlled/self-owned and reactive slots |
| Alert | Recipe | Text, semantic labels, and status styling; no dedicated wrapper |
| Alert Dialog | Gap | Specialize Dialog with explicit confirm/cancel and dismissal policy |
| Aspect Ratio | Recipe | Bounded Skyline layout/style recipe |
| Attachment | Gap | Media preview/removal composition; `choose_media` supplies selection only |
| Avatar | Recipe | Image/text composition; fallback behavior needs its own design |
| Badge | Recipe | Styled text/status composition |
| Breadcrumb | Recipe | Route-aware `navigator` and text composition |
| Bubble | Recipe | Message-bubble layout and styling |
| Button | Native/partial | Root `button`; no RUI variant/style API |
| Button Group | Recipe | Group existing buttons with shared layout |
| Calendar | Gap | Calendar selection, disabled-date rules, and optional ranges |
| Card | Recipe | Container, heading, content, and action layout |
| Carousel | Native/partial | `swiper` and `swiper_item`; no RUI compound API |
| Chart | Gap | Chart semantics/rendering require a separate renderer/capability review |
| Checkbox | Native/partial | `checkbox` and `checkbox_group` |
| Collapsible | Covered | Disclosure with controlled/self-owned state and reactive content |
| Combobox | Gap | Search/filter/selection over typed input and a MiniApp selection surface |
| Command | Gap | Searchable action list; unrelated to Minimoon's effect type `Cmd` |
| Context Menu | Browser | Right-click interaction requires a long-press/tap product design |
| Data Table | Gap | Sorting, filtering, selection, and bounded mobile data layout |
| Date Picker | Native/partial | `picker_date`; inline calendar and range selection remain absent |
| Dialog | Covered | Dialog semantics and controlled/self-owned overlays |
| Direction | Recipe | Application direction/layout policy; no direction provider |
| Drawer | Gap | Four-sided Sheet exists; drawer drag/snap behavior is absent |
| Dropdown Menu | Covered | Dropdown actions, checkbox/radio items, and tap-opened submenus |
| Empty | Recipe | Empty-state content and actions |
| Field | Gap | Shared label/help/error/validation composition around native controls |
| Hover Card | Browser | Hover-driven preview and browser positioning |
| Input | Native/partial | Typed controlled `input` with focus/blur/confirm |
| Input Group | Recipe | Input, leading/trailing text, and action layout |
| Input OTP | Gap | Segmented entry, paste/confirm policy, and mobile focus coordination |
| Item | Recipe | List-row content and actions |
| Kbd | Browser | Desktop shortcut hints have no current MiniApp requirement |
| Label | Recipe | Text and existing semantic label/description relationships |
| Marker | Recipe | Status indicator and positioning styles |
| Menubar | Browser | Desktop keyboard navigation and focus restoration |
| Message | Recipe | Message content/avatar/action layout; useful alongside a future scroller |
| Message Scroller | Gap | `scroll_view` exists; pinned-end, new-message, and history behavior do not |
| Native Select | Native/partial | `picker_selector` provides native selection |
| Navigation Menu | Gap | `navigator` supplies navigation; reusable menu state/layout is absent |
| Pagination | Gap | Page-selection model and mobile controls |
| Popover | Browser | Browser portal/collision/focus behavior needs a MiniApp overlay design |
| Progress | Gap | Reusable bounded progress/indeterminate state and semantics |
| Radio Group | Native/partial | `radio` and `radio_group` |
| Resizable | Browser | Pointer-driven pane resizing and DOM measurements |
| Scroll Area | Native/partial | `scroll_view` and typed boundary/scroll events |
| Select | Native/partial | `picker_selector` covers basic selection; custom filtering/menu behavior absent |
| Separator | Recipe | Layout divider styling |
| Sheet | Covered | Four-sided controlled/self-owned Sheet with reactive slots |
| Sidebar | Gap | Responsive navigation/collapse ownership; drawer/resizing require MiniApp design |
| Skeleton | Recipe | Loading placeholders within the existing style pipeline |
| Slider | Gap | No root slider node/event API; requires a compatibility review first |
| Sonner | Gap | Notification queue, dismissal, and action policy above host feedback |
| Spinner | Recipe | Bounded loading indicator styling |
| Switch | Native/partial | Root controlled `switch` |
| Table | Recipe | Static mobile row/cell layout; no generic HTML table renderer |
| Tabs | Covered | Nullable controlled/self-owned Tabs and reactive panels |
| Textarea | Native/partial | Typed controlled `textarea` with focus/blur/confirm |
| Toast | Native/partial | `show_toast`; custom content/actions/queue remain absent |
| Toggle | Gap | Reusable pressed-state button behavior |
| Toggle Group | Gap | Single/multiple pressed-state selection and grouping |
| Tooltip | Browser | Hover/focus timing and anchoring need a touch-first design |
| Typography | Recipe | Text/heading nodes and application styles |

RUI 0.1.0, present at the original Rabbita reference, and RUI 0.1.1 have the
same production component file set. Their generated interfaces show one added
public function, `sidebar_provider_with_input`. Minimoon already has reactive
`_with_input` forms for all content-bearing optional components; this is a
matching composition pattern, not an unimplemented Sidebar API. Upstream also
changed browser interaction tests and fixed focus/measurement behavior; a stable
component list does not mean unchanged implementation.

RUI uses browser HTML/ARIA, inline styles, and JavaScript interaction helpers.
Minimoon's components use typed MiniApp nodes, page-owned state, optional class
wrappers, and versioned generated WXSS. The existing implementation and
[component guide](../guides/testing_and_components.md) therefore establish
behavioral correspondence, not source/API/visual equivalence.

## Historical subset priorities and entry criteria (superseded)

1. **First design batch: Field and Alert Dialog.** Define required/help/error
   presentation, typed control integration, confirm/cancel ownership, and
   dismissal behavior. Reuse existing controls and Dialog where possible.
2. **Then Progress/Slider and searchable selection.** Establish the missing
   native events/semantics before choosing APIs; build Combobox/Searchable
   Select once those requirements fit the supported host boundary.
3. **Then message and feedback behavior.** Evaluate Message Scroller with
   message recipes, followed by custom Toast/Sonner only where native
   `show_toast` is insufficient. Specify scroll retention and scope-owned
   timers/queue cleanup from application cases.
4. **Later, demand-driven candidates.** Calendar/ranges, Attachment, Input OTP,
   Pagination, Data Table, Navigation Menu/Sidebar, Drawer, and Toggle/Toggle
   Group need concrete application use. Promote recipes such as Avatar/Card
   only when recurring behavior justifies a reusable package API. Chart needs
   its own renderer decision.

The list above records the original evaluation order, not the current backlog.
The full migration superseded that subset. Its entry criteria were to record
its dogfood scenario, native substitute, exact remaining behavior, source and
license decision, and the intended root/protocol compatibility impact.
The 0.1.x root interface is locked: new root controls, semantic variants, or
protocol fields require a separately planned versioned compatibility change.
Optional-package additions must preserve existing APIs and theme contracts.

Each implemented component must pass native/JS normalized-tree behavior tests,
controlled/self-owned and reactive-slot checks where applicable, keyed/hide/
dispose ownership checks, generator/API/size gates, and the affected Conformance
interactions. Changed generated bytes require fresh fingerprint-bound real-host
validation. The [roadmap](../roadmap.md) owns scheduling; this pinned audit
preserves the historical comparison, while the current UI map owns completion.

## 2026-12-30 follow-up

The Rabbita study checkout was fast-forwarded to [4aadee0](https://github.com/moonbit-community/rabbita/commit/4aadee07f688f3224dff18c36d89031b06e3bcb5).
The only change after the previous review point was the migration of one
expected-panic test to the current MoonBit attribute syntax. Minimoon keeps the
same syntax in its own tests until the local compiler and test runner gate
confirms identical behavior.

The Xilem study checkout was fast-forwarded to
[57a920fe](https://github.com/linebender/xilem/commit/57a920fe). The update
reorganizes modules and reexports and adds lifecycle test infrastructure. It
does not add a Rust dependency or an application-facing Minimoon API. The
useful reference remains its mount, update, rollback, hide and unmount test
coverage.

The earlier Rabbita dynamic dependency fix exposed a matching Minimoon defect.
The page-owned graph now refreshes dirty children before evaluating a parent,
preserves parent edges during dirty propagation, and recomputes a dirty node
even when a child changes during the same read. Equal input writes still avoid
dirty propagation. The regression suite covers switch, enumerate, bounded
enumerate, assoc and assoc_by on Native and JS. No upstream runtime or UI
module is imported.

The root source candidate is core 0.4.2. The independently published UI remains
0.2.1 and retains its core 0.4.1 dependency. This reference refresh changes no
license, provenance pin, public UI API, Contract, ABI or renderer protocol.

## 2026-12-31 follow-up

The Rabbita reference remains at [4aadee0](https://github.com/moonbit-community/rabbita/commit/4aadee07f688f3224dff18c36d89031b06e3bcb5).
The Xilem study was refreshed to [c01861d](https://github.com/linebender/xilem/commit/c01861d917de16f35a7ceb738d6142a7512a2e7d),
which is the current upstream HEAD at this review. The newer Xilem changes are
limited to module organization and lifecycle test infrastructure. They do not
justify a runtime import or a public Minimoon API change.

The checked commits and review dates are recorded in
[`upstream_facts.json`](upstream_facts.json). `check:upstream` compares both
records with remote HEAD and blocks a release when either reference advances
without a new audit conclusion.

## 2026-12-29 follow-up

The [Rabbita 0.19.0 to 0.20.0 comparison](https://github.com/moonbit-community/rabbita/compare/e379b13c9efbb814f9c4ba18824fd5fdd1b9cf61...61f32ccc0e92014d4fec8e48c147dfc2d7e5151e)
contains one change, [on-demand serving of bundled static assets](https://github.com/moonbit-community/rabbita/pull/295).
Rabbita now uses `moonbitlang/moonback@0.10.0`. Warren `0.6.0` adds
`moonbit-community/bundle@0.1.0` to package server assets as ZIP files.
RUI remains at `0.5.4`. The change leaves RUI and the incremental graph untouched.
The [two subsequent commits through 197b156](https://github.com/moonbit-community/rabbita/compare/61f32ccc0e92014d4fec8e48c147dfc2d7e5151e...197b156900e911136624f9d71e19d54c3d3a7743)
cover Warren's Devhub type and native build cache reuse.

Skyline consumes the generated `dist/` directory directly. Keep the existing
resource checks and deterministic rebuild tests. The server-side ZIP loader
has no role in the MiniApp host, so this review adds no runtime dependency or
new UI behavior.

## 2026-12-21 follow-up

The reference point for this review was Rabbita `0.19.0` at tag
[`rabbita-v0.19.0`](https://github.com/moonbit-community/rabbita/tree/e379b13c9efbb814f9c4ba18824fd5fdd1b9cf61),
commit `e379b13c9efbb814f9c4ba18824fd5fdd1b9cf61`. The RUI module at the same
revision is `0.5.4` and remains MIT-licensed. Rabbita `0.19.0` declares only
`moonbitlang/moonback@0.9.0`. RUI `0.5.4` declares
`moonbit-community/rabbita@0.18.0`, `Yoorkin/shiki@0.1.2` and
`moonbit-community/cmark@0.4.19`.

This is a reference refresh. Minimoon does not import these modules and does
not replace its page-owned transaction graph with Rabbita's browser runtime.
The adapted implementation provenance remains recorded at RUI 0.3.6 for the
native recipes and at the earlier Rabbita revisions for copied or adapted
source boundaries.

| Current upstream observation | Minimoon decision |
| --- | --- |
| RUI expands compound components, scoped providers and controlled/self-owned state patterns | Keep the local `Val`/`Emit` and page-owned scope model. Add behavior coverage where the pattern maps to Skyline semantics |
| Calendar and date picker cover multiple and range selection | Preserve the local `CalendarDate` and `DateSelection` models. Test reverse ranges, duplicate multiple choices and batched events |
| Form, Field, Label and Input Group make validation relationships explicit | Keep `FieldState`, typed semantics and application-owned validation. Test label, description, error and reset transitions |
| Scroll Area and Message Scroller use retained content and measured layout | Keep keyed content revisions and measured host replies. Reject stale measurements and preserve history offsets |
| Data Table, Menu, Dialog and Drawer use explicit state machines | Keep native MiniApp event routing and page-owned layers. Test batched state reduction, disposal and hidden-surface cleanup |
| The upstream repository provides a broad component-level e2e matrix | Use the matrix as a local regression checklist. Do not copy browser-only fixtures or DOM/ARIA implementations |

The next local regression set covers the retained graph rollback boundary, field
semantics, calendar and data-table batches, and same-key message content
revisions. These tests verify Minimoon behavior and do not establish browser
visual parity. No public UI API, protocol version or resource identifier is
added by this follow-up.

## 2026-09-12 follow-up

Reviewed against Minimoon `052d7af`. The upstream review point is
[`0a5836a3d303b7390d7067894ba8471cbd4ffcdf`](https://github.com/moonbit-community/rabbita/tree/0a5836a3d303b7390d7067894ba8471cbd4ffcdf).
The [comparison from `b1291945` to this revision](https://github.com/moonbit-community/rabbita/compare/b1291945fd0201a0b5b39513b88585d6122db7bc...0a5836a3d303b7390d7067894ba8471cbd4ffcdf)
contains 11 commits. This is the review interval for the changes below.

Original provenance remains Rabbita 0.13.1 at `6392a57` for Duplix/slotmap,
`b6cbf52` for the private erased-value wrapper, and Rabbita 0.15.6 / RUI 0.1.1
at `b1291945` for the native UI inventory. The HTTP builder and scoped RUI 0.1.2
input/textarea review remain at `eccae750`. The new review revision replaces
none of those source pins.

| Scope | Previous comparison | Reviewed source and decision |
| --- | --- | --- |
| Rabbita | 0.15.6 | [Source manifest](https://github.com/moonbit-community/rabbita/blob/0a5836a3d303b7390d7067894ba8471cbd4ffcdf/rabbita/moon.mod) is 0.15.8; assess the relevant changes below individually |
| RUI | 0.1.1 | [Manifest](https://github.com/moonbit-community/rabbita/blob/0a5836a3d303b7390d7067894ba8471cbd4ffcdf/rui/moon.mod) is 0.1.2; only `rui/moon.mod` changed, updating version/dependencies |
| Warren | No local dependency; upstream 0.3.3 | [Manifest](https://github.com/moonbit-community/rabbita/blob/0a5836a3d303b7390d7067894ba8471cbd4ffcdf/warren/moon.mod) remains 0.3.3; only its async dependency changed from 0.19.3 to 0.21.0 |
| Vite plugin | No local dependency; upstream 0.2.0 | [`@rabbita/vite`](https://github.com/moonbit-community/rabbita/blob/0a5836a3d303b7390d7067894ba8471cbd4ffcdf/vite-plugin/package.json) remains 0.2.0; no changes in this interval |
| Duplix, slotmap, erased values and HTTP | Locally maintained adaptations or API references | Corresponding upstream implementations did not change in this interval; no source migration is needed |

Source versions and publication observations are separate. On 2026-09-12,
the latest [GitHub release](https://github.com/moonbit-community/rabbita/releases/tag/rabbita-v0.15.6)
was Rabbita 0.15.6, while [Mooncakes documentation](https://mooncakes.io/docs/moonbit-community/rabbita)
displayed 0.15.7. The source manifest above establishes 0.15.8 in the reviewed
tree; this audit does not establish registry availability for that version.

The RUI generated interface is byte-identical at the
[original UI baseline](https://github.com/moonbit-community/rabbita/blob/b1291945fd0201a0b5b39513b88585d6122db7bc/rui/pkg.generated.mbti)
and the [new review point](https://github.com/moonbit-community/rabbita/blob/0a5836a3d303b7390d7067894ba8471cbd4ffcdf/rui/pkg.generated.mbti):
97,727 bytes, SHA-256
`f66d008caf462fb2705f4a1be2f6b50c86986dd4773dc19431540dc7ff5473ef`.
The existing [migration inventory](../../ui/docs/rui_api_map.json) of 428 public
functions and 89 public types (517 symbols) therefore needs no added entries
for this interval. Its 0.1.1 provenance remains
accurate; the scoped 0.1.2 input review does not imply a separate component
implementation delta.

| Upstream change | Minimoon decision |
| --- | --- |
| [PR #179: HTML memoization and empty-fragment moves](https://github.com/moonbit-community/rabbita/pull/179) | Review empty/keyed subtree moves, retained-cache lifetime and current event handlers. Existing `Val` composition and retained normalization cover the local optimization boundary; no new `memo` API or browser VDOM migration is required |
| [PR #165: cross-realm pointer events](https://github.com/moonbit-community/rabbita/pull/165) | Browser DOM event handling; MiniApp events use typed host payload decoding, so no port is required |
| [PR #174: SSR rendering timeout](https://github.com/moonbit-community/rabbita/pull/174) | Server rendering lifecycle; Minimoon has no SSR path to update |
| [PR #176: workspace dependency alignment](https://github.com/moonbit-community/rabbita/pull/176) | Upstream workspace maintenance; at this review point local core declared async 0.21.2 and x 0.5.1, and imports neither Warren nor the browser runtime |

The follow-up adds local regression scenarios in
[`tree_diff_wbtest.mbt`](../../src/renderer_miniapp/tree_diff_wbtest.mbt)
for empty nodes, empty/nonempty fragments, text and element shapes, with keyed
moves reconstructed to the exact target tree;
[`page_program_wbtest.mbt`](../../src/renderer_miniapp/page_program_wbtest.mbt)
for retained-cache pruning and reuse; and
[`authoring_test.mbt`](../../src/authoring_test.mbt)
for real-page state, current callbacks, removed-handler `unknown_event` results,
and remounting. These scenarios exercise Minimoon's own behavior without copying
upstream implementation. This review records the test scope, not an independent
claim that validation passed; the repository gates and exact-fingerprint host
evidence remain the validation authorities.

## 2026-10-14 follow-up

Reviewed against Minimoon `ff2f777` (core 0.2.7 / UI 0.1.5). The upstream
review point is
[`7d5940fed9b1ba795c84582394024233997ec267`](https://github.com/moonbit-community/rabbita/tree/7d5940fed9b1ba795c84582394024233997ec267).
The [interval from the previous review](https://github.com/moonbit-community/rabbita/compare/0a5836a3d303b7390d7067894ba8471cbd4ffcdf...7d5940fed9b1ba795c84582394024233997ec267)
contains 61 commits, including merges. Review dates do not replace the original
Duplix/slotmap, erased-value, HTTP or UI source pins and their license notices.

| Scope | Previous reviewed source | New reviewed source |
| --- | --- | --- |
| Rabbita | 0.15.8 | [Manifest](https://github.com/moonbit-community/rabbita/blob/7d5940fed9b1ba795c84582394024233997ec267/rabbita/moon.mod) is 0.16.5; the latest observed GitHub release is [0.16.4](https://github.com/moonbit-community/rabbita/releases/tag/rabbita-v0.16.4) |
| RUI | 0.1.2 | [Manifest](https://github.com/moonbit-community/rabbita/blob/7d5940fed9b1ba795c84582394024233997ec267/rui/moon.mod) and [GitHub tag](https://github.com/moonbit-community/rabbita/releases/tag/rui-v0.3.6) are 0.3.6; module ownership changed to `moonbit-community/rui` |
| Warren | 0.3.3 | [Manifest](https://github.com/moonbit-community/rabbita/blob/7d5940fed9b1ba795c84582394024233997ec267/warren/moon.mod) is 0.4.5 |

These are source and GitHub publication observations on the review date, not
claims of Mooncakes installation availability. Minimoon imports none of these
modules. Its async dependency is already 0.22.4.

| Upstream change | Local applicability and decision |
| --- | --- |
| [Explicit trait methods](https://github.com/moonbit-community/rabbita/commit/f8b477b) and compiler compatibility | Duplix, scope and slotmap implementation diffs contain explicit trait exports, without a substantive graph algorithm change. Preserve Minimoon's page-owned roots, transaction rollback and branch caches; the current toolchain migration handles local compatibility |
| [Standard typed Promise](https://github.com/moonbit-community/rabbita/blob/7d5940fed9b1ba795c84582394024233997ec267/rabbita/js/async.mbt) and command wrappers | Preserve the typed MiniApp command boundary and existing page disposal, stale-result and reentrant cancellation tests; no browser Promise API migration is required |
| [Reset omitted DOM properties](https://github.com/moonbit-community/rabbita/commit/9b5d32f) and [correct DOM property names](https://github.com/moonbit-community/rabbita/commit/3d1a64c) | Adopt the behavioral regression requirement. Local normalized `props` replacements and typed WXML bindings use a different mechanism; do not copy DOM `null` resets or browser property names into the MiniApp protocol |
| [HTTP base URI preservation](https://github.com/moonbit-community/rabbita/commit/4b6322f) | Local requests require absolute HTTPS URLs and use `wx.request`; there is no document base URI to migrate |
| [Native HTML dialog implementation](https://github.com/moonbit-community/rabbita/blob/7d5940fed9b1ba795c84582394024233997ec267/rui/dialog.mbt), related scope removals and `command_box` rename | Browser-native visibility/focus does not replace Skyline layers. Keep `UiContext`, explicit `Val` state, page-owned layers and existing public names |
| [Nova styling and Markdown](https://github.com/moonbit-community/rabbita/blob/7d5940fed9b1ba795c84582394024233997ec267/rui/README.mbt.md) | Retain local Vega-v1. Nova, a MiniApp Markdown renderer and Drawer edge gestures need separate application requirements and native-host designs |
| Warren asset embedding, SSR and embedded minifier | No corresponding MiniApp server deployment requirement; retain the verified CommonJS/Bun build boundary. Vite plugin changes in this interval concern test fixtures |

The RUI 0.3.6 public interface has changed substantially. The existing
[517-symbol map](../../ui/docs/rui_api_map.json) remains an inventory of RUI
0.1.1, with the previously documented scoped 0.1.2 review. It is not a full
0.3.6 compatibility assessment. This follow-up neither re-labels that map nor
imports new upstream implementations.

### Property-reset regression scope

The renderer replaces a complete normalized `props` field when it changes.
The host lowers input/textarea changes to individual fields only when no
property disappears; removal retains complete replacement semantics. Existing
tests cover selection removal, overlapping writes, focus preservation and
page-owned cancellation. The follow-up extends that coverage at three boundaries:

- Normalization and diff: optional keys disappear, `false`, zero and empty
  strings survive, and applying a patch reconstructs the exact next tree
  without mutating the previous tree, including keyed reorders.
- Public core/UI components: controlled text clears, checked/disabled values
  reset, re-enabled inputs accept events, and stable keyed controls retain
  their current event bindings. Required text values reset to `""`; their
  public contract is not made optional.
- Executed host templates: ordinary and App-enabled hosts apply removal,
  re-addition, mixed whole/leaf writes and structural updates to the same
  final data tree as the checked protocol, without changing input commands.

These are automated behavior checks, not native focus, IME or widget acceptance.
The [Developer Tools handoff](../operations/miniapp_devtools_validation.md#property-reset-follow-up)
maps existing interactions and records scenarios without a dedicated host UI.
No fixture controls or generated smoke checklists are added by this follow-up.
Any actual implementation repair that changes artifact bytes requires renewed
validation for the affected fingerprints.

### Property-reset host handoff

This follow-up adds automated property-reset coverage without adding fixture
controls. Use the existing interactions below when validating the unchanged
candidate, together with the [full Developer Tools procedure](../operations/miniapp_devtools_validation.md):

| Existing location | Manual check |
| --- | --- |
| Draft Editor title input and body textarea | Enter text, clear it completely, then type again with English and Chinese IME. Values must not return; focus/selection behavior must remain consistent with the typing checklist |
| Runtime Lab | Run `Reset controlled input` and `Reconcile controlled native values`; verify the existing identity, value and renderer-stat expectations in the full procedure |
| Runtime Lab local cards | Change switch/textarea state, hide/show and reorder cards, then remove/restore a card; verify retained versus newly created local state and stopped subscriptions |
| UI Forms | Clear and re-enter input/textarea text, toggle enabled choices and exercise form reset. Disabled examples remain inert; do not infer dynamic re-enabling from a statically enabled control |

Optional input-property removal/re-addition, dynamic disabled-to-enabled
transitions and mixed whole-property/leaf writes have additional automated
coverage. These fixtures do not expose dedicated controls for every such
transition. Do not record those cases as manually passed based on the simulated
host or the interactions above. In particular, automated data-tree equality
does not establish native focus, selection, IME or default-property behavior.

Keep the original artifact fingerprints when only tests and these repository
instructions change. If a reproduced defect requires a production repair,
rebuild and validate every affected fixture at its new fingerprint. The
generated smoke checklist itself is fingerprinted and must not be edited to
describe these extra checks. Record actual host results only through the
normal local evidence workflow. This detailed handoff remains repository-only;
the packaged guide links here to preserve the archive's required reserve.
