# RUI → Minimoon UI migration

## Core 0.3.0 / UI 0.2.0

The source candidate requires `lampclaw/minimoon@0.3.0` and
`lampclaw/minimoon_ui@0.2.0`. Use a source workspace until registry availability
is recorded. Existing component calls remain supported. Keep the old
`rui_api_map.json` as historical RUI 0.1.1 evidence; the new
`rui_036_api_map.json` covers all 655 consumer-facing root/Markdown symbols at
`7d5940fed9b1ba795c84582394024233997ec267`. Internal checkbox_view is excluded.
The offline API gate verifies snapshots, hashes, symbol coverage, duplicates
and local source/test paths without accessing upstream.

Nova is now the default. For the original visual recipe use
`@theme.theme(preset=VegaV1)`; for token construction use
`@theme.tokens(preset=VegaV1)`. Existing `Tokens` fields and custom overrides
remain valid. Nova uses native hexadecimal neutral/destructive colors, compact
32px buttons/inputs and scoped component rules; this is native adaptation,
not browser pixel parity. Touch surfaces such as Drawer handles remain 44px.
Resources now identify as `lampclaw/minimoon_ui/native-v2`; rebuild the provider
output for either preset. The showcase switches presets without remounting
the page or resetting component state.
The [recipe audit](nova_recipes.md) maps all 64 native component families.

Import `/markdown` explicitly and include its resource feature. It introduces
the separately pinned cmark 0.4.20 parser only into importing applications.
Use a unique document `id`, `on_link`/`on_anchor` for application commands,
and optional custom heading/code renderers. The public `Heading` type does not
expose parser types. Raw HTML is text, rewritten destinations are sanitized,
math/Mermaid remain source, and no clipboard capability is added. See the
[package guide](../src/markdown/README.mbt.md), including its `moonx` build step.

`drawer` and `drawer_controlled` accept `swipe_area` in native pixels, default
zero. A positive value captures the exterior edge beside an already open
panel in any of four directions. It uses a 6px directional lock and the
existing measured drag thresholds; transverse/wrong-way gestures cancel.
Static edge taps follow `close_on_overlay`. Closed panels have no edge opener.

Core adds opaque `Inline`, `inline_text`, `inline_image` and `inline` for native
span/text/image flow. Generic `span` retains its previous block behavior.
Regenerate the entire host: Contract 11 and runtime ABI 14 stay fixed, but
renderer protocol is now 9. Old protocol 8 artifacts must not be mixed with
these new nodes. Both fixtures have changed and need fresh, exact-fingerprint
Developer Tools acceptance. Public tracked summaries remain pending.



The native package is `lampclaw/minimoon_ui` (import as `@ui`), with `headless`, `theme` and `resources` subpackages. It depends on `lampclaw/minimoon`; applications do not need Rabbita, a DOM runtime, mutable signals, or handwritten bridge JavaScript.

## Scope and provenance

The baseline is Rabbita **0.15.6**, RUI **0.1.1**, commit `b1291945fd0201a0b5b39513b88585d6122db7bc`. The audit includes every declaration in upstream `rui/pkg.generated.mbti`: **428 public functions (including methods), 89 public types, 517 symbols**. The 64 component-family inventory is only a navigation aid, not proof of capability parity.

The [2026-09-12 upstream follow-up](../../docs/reference/rabbita_and_rui_audit.md#2026-09-12-follow-up)
reviewed `0a5836a3` (RUI 0.1.2): only its module manifest changed since this
baseline, and the generated interface remains byte-identical. The original
source pin and 517-symbol inventory remain unchanged.

The [2026-10-14 follow-up](../../docs/reference/rabbita_and_rui_audit.md#2026-10-14-follow-up)
reviewed `7d5940f` (Rabbita source 0.16.5 / RUI 0.3.6). RUI now has breaking
HTML-dialog API changes, Nova styling and a Markdown package. The native
implementation retains its page-owned layers, existing public API and Vega-v1
theme. The 517-symbol map still describes RUI 0.1.1; it is not evidence of
complete RUI 0.3.6 parity. Property-reset regression checks follow the relevant
behavior without importing the browser implementation.

The [2026-12-21 follow-up](../../docs/reference/rabbita_and_rui_audit.md#2026-12-21-follow-up)
reviews Rabbita `0.19.0` and RUI `0.5.4` at commit
`e379b13c9efbb814f9c4ba18824fd5fdd1b9cf61` as a current reference only. The
native recipe and source provenance remain pinned to RUI 0.3.6. New reference
patterns are evaluated through local form, calendar, data-table, message
retention and transaction tests. No browser runtime, DOM API or upstream module
is added to the Minimoon dependency graph.

The [2026-12-29 review](../../docs/reference/rabbita_and_rui_audit.md#2026-12-29-follow-up)
found no RUI changes in Rabbita `0.20.0`. Its new static asset handling
applies to server deployments.

[The machine-readable API map](rui_api_map.json) records each symbol, original interface line, local implementation path, migration classification, and any unresolved capability. `adapted` means a native equivalent, `consolidated` means shared builders/types or explicit state replace several upstream parts, `native_substitution` means a deliberately different host mechanism, and `partial` means a known substantive gap. Classification never promises identical signatures, pixels, or browser behavior.

RUI is MIT-licensed; the pinned source and its third-party notices were reviewed before implementation. The repository’s [third-party notice](../THIRD_PARTY_NOTICES.md) records the retained Rabbita/RUI, shadcn/ui, and React DayPicker attribution. Vega-v1 is a locally owned native theme adaptation, not runtime-loaded upstream CSS.

## Application model

Create UI components inside a `Page` builder. Stateful components either own local state or accept `Val` and `Emit` through their `*_controlled` forms. Use `@ui.stack` to combine independently allocated component values; do not allocate local state inside a changing render callback.

Input and textarea deliberately use the simpler RUI-style controlled shape:
`input(value~, on_input~, ...) -> Node` and `textarea(...) -> Node` are pure
builders and can run inside `Val.view`. Use `input_stateful` or
`textarea_stateful` only when the widget should own its value. The former
`input_controlled`/`textarea_controlled` names are removed from the current
API. `text_field(state, value, on_input, ...) -> Val[Node]` combines
application-owned text, reactive validation/options, semantic associations and
one local focus state. Create it once in the page/component builder, not in
`view`. `focused` controls native theme presentation; `InputOptions.focus` is
the separate programmatic focus request. No browser `:focus` selector is assumed.

This scoped authoring adjustment references RUI 0.1.2 source at
`eccae7507360aec8465469bafb7fb4da5b260a2a` (2026-09-08); the complete migration
inventory above remains pinned to 0.1.1. It does not claim full 0.1.2 parity.

Wrap pages that use floating content or toasts in `@ui.root(page, context => ...)`. The root owns the layer viewport, visibility lifetime, and toast queue. Declare the core `MeasureNodes` page capability when using measured surfaces, custom/multiple sliders, resize handles, or scroll-anchor measurement. Measurement requires rendered host nodes and participates in render-acknowledgement ordering; closing/disposal rejects obsolete replies.

| Upstream mechanism | Native replacement |
| --- | --- |
| Rabbita HTML and mutable scope stores | Minimoon `Node`, `Val`, `Cmd`, `Emit`, and page-owned local state |
| DOM portals / global popup ID registry | Transactional `layer` / `layer_root`; explicit controlled open values |
| CSS anchors / bounding-client-rect | Typed `measure_nodes` + headless placement with viewport bounds |
| Pointer/keyboard-driven range controls | Native slider or measured touch multi-thumb implementation |
| Browser dialog, hover, contextmenu events | Native layers and touch/tap/long-press interaction policies |
| DOM input/paste/IME handling | Native input, textarea, picker, radio/checkbox group, switch |
| CSS scrollbars / ResizeObserver | Native scroll-view and typed scroll/measurement events |
| Anchor `href`, target/download, raw DOM attrs | Typed `Route` / application `Cmd`, native semantics, class/style |
| OKLCH, color-mix, browser-global styles | Hex theme tokens, scoped `mmui-*` WXSS and explicit light/dark assets |

Browser-only focus selectors, arbitrary document mutation, keyboard shortcuts, mouse hover, and downloadable anchors are not silently simulated. A native edit-locked input uses the native disabled editing behavior for `read_only`; it is not a selectable browser readonly input. Platform-owned native-picker choices intentionally do not reproduce browser optgroup appearance. A displayed keyboard hint (`kbd` or command shortcut) is presentation, not a registered system keyboard handler.

Native Carousel uses the platform swiper’s fixed slide extent; arbitrary DOM flex-basis and measured multi-visible snapping are not part of this adaptation. MessageScroller uses keyed height-delta anchoring instead of per-element browser `overflow-anchor`; increment `content_revision` for streamed edits or asynchronous resizing without key changes. Its jump buttons can be hidden or rendered through `render_button(direction, command, disabled)`. Chart provides the same category of legend/tooltip/palette primitives as upstream, not a plotting engine.

## Component capability mapping

The JSON map is the exhaustive symbol-level reference. The important consolidations are:

| Families | Native capabilities / consolidation |
| --- | --- |
| Foundation, typography, card, item, marker, message, bubble | Native semantic content slots, typed tones/sizes/orientation/alignment, rich content and command-based actions |
| Avatar | Source-keyed loading/error state, fallback, image load/error notifications, group/badge slots |
| Field, Form, Input, Textarea | Label/error/description associations, native form events, focus/blur, input options and application validation |
| Checkbox, RadioGroup, Switch, NativeSelect | Controlled/local native controls; mixed checkbox state; disabled/read-only/invalid state; keyed options |
| Toggle, ToggleGroup | Controlled pressed/selection state, canonical single/multiple values, custom content, typed size/variant/spacing |
| InputGroup, InputOTP | Typed addons/actions; one native IME/paste input with custom OTP slots and completion transition |
| Progress, Slider | Bound normalization; native progress; range snapping, multi-thumb distance, vertical/RTL touch and cancellation |
| Accordion, Collapsible, Tabs | Shared `Panel`; key validation, enabled fallback, icon/custom trigger, forced mount and controlled state |
| Select, Combobox, Command | Keyed options, measured floating surfaces; select custom value/item/content; combobox state/chips; command filter/query provider |
| Dialog, AlertDialog, Sheet, Drawer, Popover, Tooltip, HoverCard | Shared native surfaces/layers; touch policy, placement and explicit open/close state replace browser scopes |
| ContextMenu, DropdownMenu, Menubar | Shared action/check/radio/submenu item tree instead of duplicate browser scope types |
| NavigationMenu, Sidebar | Provider state and rich slots; selected submenu viewport; separate mobile-open/collapse state and native navigation |
| Calendar, DatePicker | Validated `CalendarDate`, `DateSelection` single/multiple/range and preset selection; fields replace date getters |
| Table, DataTable, Pagination | Native table slots/spans, explicit row/column state, numeric sorting/search/visibility/selection/pagination |
| Carousel, ScrollArea, Resizable, MessageScroller | Native swiper/scroll-view, controlled sizes, typed touch gestures and keyed message anchoring |
| Chart | Styled legend/tooltip/data presentation primitives; not a plotting engine, matching upstream scope |
| Toast, Sonner | One page-owned queue, explicit show/dismiss/dismiss-all, actions/duration/variants/positions |
| Theme, Direction, resources | Local Vega-v1 light/dark + LTR/RTL, validated feature IDs/dependency closure and generated WXSS/assets |

## Forms and custom widgets

Set `name` on actual native form controls. Native submission yields a `Map[String, Json]`. For custom widgets (for example a multi-thumb slider, Select, or ToggleGroup), render `form(values=...)` with the current controlled values; those explicit values override same-named native values. This is an intentional data-flow boundary, not hidden HTML input emulation.

Handle `on_reset` to reset controlled/local application state. Native reset cannot mutate a `Val` owned by the application. Validation remains in Elm-style model/update logic and is rendered through `FieldState`/semantics; there is no implicit browser constraint-validation or third-party schema engine.

## Theme and resources

Use `@theme.theme(mode=Dark, direction=Rtl)` or the light/LTR defaults, with typed token overrides. Theme state is passed to `@ui.root` or the smaller theme/direction wrapper; no process-global theme mutation occurs.

The native resource provider accepts an array of feature IDs. An empty array selects all; unknown IDs fail; duplicates are removed and transitive dependencies are included in canonical order. The bundle contains scoped WXSS and explicit light/dark SVG variants under `assets/mmui/`. The app build fingerprints these resources with its generated artifacts. CSS and asset selection do not import a browser Tailwind runtime.

Selection is group-based, not per-component CSS tree shaking. Base, foundation, compound and attachment rules plus six theme icons are shared; form rules are added when required. The feature inventory describes the canonical request/dependency closure, not an exact selector-to-component export boundary.

## Verification and remaining work

The API map’s `capability_gaps` retains the implementation audit trail: the five identified extension groups have been resolved through implementation inspection and relevant tests, not merely by adding exported names. Real-host evidence is a separate developer-local input. The final symbol inventory contains no missing/extra entries, and every local replacement was checked against the generated public interfaces; no private implementation symbol is advertised as an application API.

Automated coverage includes native and JavaScript component tests for mixed/readonly controls, Unicode OTP/paste/completion, disabled choice guards, reactive select behavior, avatar stale-source events, disclosure forced mounting/key recovery, and gesture measurement/release/cancel/lifecycle boundaries. Same-frame event batches are covered explicitly: semantic toggle/selection requests reduce against current state, obsolete choices are rejected, and OTP completion observes earlier inputs in the batch. Theme/resource tests verify deterministic feature resolution and native-safe assets. The showcase contains all 64 families and generated-host validation checks class/resource/host parity.

**Public reports retain Developer Tools `pending`.** Actual WeChat Developer Tools / Skyline results are recorded only in ignored, fingerprint-bound local evidence. No test snapshot, generated report, or API status replaces that evidence. Follow the repository’s Developer Tools procedure with the exact generated artifact fingerprint before claiming a host pass or release readiness; unchanged fingerprints retain matching evidence, and changed artifacts require renewed validation.
