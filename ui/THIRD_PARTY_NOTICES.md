# Minimoon UI provenance

The current native recipe and public capability review is pinned to RUI 0.3.6
at Rabbita commit `7d5940fed9b1ba795c84582394024233997ec267`:
https://github.com/moonbit-community/rabbita/tree/7d5940fed9b1ba795c84582394024233997ec267/rui
The retained upstream MIT license accompanies the offline interface snapshots
in `docs/upstream/rui-0.3.6/LICENSE`. Nova recipes are adapted to finite native
WXSS, hexadecimal colors, page-owned layers and touch controls; browser DOM,
CSS anchors, `:has`, hover/keyboard and top-layer mechanics are not imported.

The current reference-only audit also covers RUI 0.5.4 at Rabbita commit
`e379b13c9efbb814f9c4ba18824fd5fdd1b9cf61`:
https://github.com/moonbit-community/rabbita/tree/e379b13c9efbb814f9c4ba18824fd5fdd1b9cf61/rui
This newer revision is used for capability and behavior comparison. It is not
the source pin for the native recipes below and is not a runtime dependency.

Optional Markdown uses `moonbit-community/cmark@0.4.20` (Apache-2.0, with the
retained ISC notice for cmarkit). The reviewed immutable registry source is
https://download.mooncakes.io/user/moonbit-community/cmark/0.4.20.zip
(SHA-256 `07b43bc6ec82449db5cfdc99acfe2de8736d59bd2f8a2602d176c9cadfe01b1c`).
This external dependency uses `moonbit-community/unicode@0.7.1` and runs
`moonx` to generate its entity table. The MiniApp runtime is MoonBit JavaScript.
The native renderer is independently implemented, with public callback and
Heading types rather than a browser renderer or exposed cmark AST.

This module adapts public component capabilities and visual recipes from RUI 0.1.1,
Rabbita 0.15.6 commit b1291945fd0201a0b5b39513b88585d6122db7bc (2026-09-05).
Source: https://github.com/moonbit-community/rabbita/tree/b1291945fd0201a0b5b39513b88585d6122db7bc/rui
The native MiniApp implementation does not import Rabbita's browser runtime.
The module LICENSE retains the original RUI MIT notice. The source mapping is
maintained in the [native migration map](https://github.com/lucavance/minimoon/blob/main/ui/docs/migration.md).
Minimoon core retains its separate Apache-2.0 license.

The controlled input/textarea authoring shape was additionally reviewed against
RUI 0.1.2 source at `eccae7507360aec8465469bafb7fb4da5b260a2a`
(2026-09-08). This is a scoped authoring update, not a claim that the complete
0.1.2 interface has been migrated or published. The original 0.1.1 symbol map
remains the migration inventory; native focus classes and lifecycle remain
Minimoon-specific. RUI's MIT notices below continue to apply.

# Third-party notices

The following upstream description and license notices are retained from the
pinned RUI source. Its HTML/browser description refers to upstream RUI, not
to this native Minimoon implementation.

Rabbita UI translates visual recipes and public component conventions from
shadcn/ui's Vega style. Calendar focus behavior additionally follows React
DayPicker, which shadcn/ui wraps. The MoonBit implementation is original and
uses Rabbita-native HTML, ARIA, browser primitives, and incremental state.

## shadcn/ui

MIT License

Copyright (c) 2023 shadcn

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

## React DayPicker

The MIT License (MIT)

Copyright (c) 2014-2025 Giampaolo Bellavite <io@gpbl.dev> and contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
