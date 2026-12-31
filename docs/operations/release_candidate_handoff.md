# Release candidate handoff

The Phase 2 source candidate is core `0.5.0` with UI `0.3.0` and runtime ABI 14.
It remains unpublished. Core `0.4.2` is the latest published package and UI `0.2.1`
remains immutable with its core `0.4.1` dependency. Publish only after the candidate
checks, exact host evidence and fresh consumers are complete.
Local validation evidence
for both maintained fixtures is fingerprint-bound and Git-ignored. Public
reports are restored to candidate state before a branch is handed off.

The authorized core-only `0.3.3` publication completed on 2026-11-19 from
frozen commit `34649c41239dbf6566fdd3acccae39d733673d06` after Test CI,
local candidate and release gates, archive parity and registry consumers passed.
The registry consumer paired core `0.3.3` with published UI `0.2.0`, which
declares core `0.3.0`. See the [publication receipt](../project_status.md#core-033-publication).

<!-- minimoon:historical:start -->
The explicitly authorized core-only `0.3.2` publication completed on 2026-10-29
from frozen commit `0b0b2f22258319d017bc3f38d105f06171b982d5`, after Test CI,
local candidate/release gates, archive parity and fresh registry consumers passed.
UI remains the immutable `0.2.0` with its original core `0.3.0` declaration.
See project status for the receipt; earlier release records below are historical.
Future publication requires separate authorization and all release gates.

The user-authorized core-only `0.3.1` publication completed on 2026-10-20
from frozen commit `bd6a465cef1e8ef57ad708a9e054e214e4f0b504` after all local/CI gates,
archive review and fresh registry consumers passed. It adds optional paginated
queries and CLI watch repairs while preserving Contract 11 / ABI 13 / protocol 9.
UI remains the immutable published `0.2.0` with its original core `0.3.0`
declaration and was not republished. The core archive is
`_build/publish/lampclaw-minimoon-0.3.1.zip`; its registry checksum matches
the reviewed ZIP. See project status for the publication receipt. Future
publications require separate authorization and all gates below.

<!-- minimoon:historical:end -->
<!-- minimoon:historical:start -->
This workflow keeps deterministic Linux validation, real Skyline acceptance
and explicit local registry publication distinct. The previous published pair
was core `lampclaw/minimoon@0.3.0` and UI `lampclaw/minimoon_ui@0.2.0`;
UI declares core `0.3.0`. It uses Contract 11 / ABI 13 / renderer protocol 9.
The user-authorized publication completed on 2026-10-16 from frozen commit
`7d54538`, merged and pushed to `main`, after both CI jobs, local release gates,
matching local host evidence and archive review passed. Core was published
first, its fresh registry consumers passed, and UI was published from the
independent reviewed extraction. Final pair consumers and archive comparisons
passed. Changed fingerprints require renewed Developer Tools validation;
future publication requires separate authorization.
The ordered publication examples later in this document describe the completed
0.2.7 / 0.1.5 release; substitute only separately reviewed future versions.
Actual published versions and historical checkpoints
are recorded in [project status](https://github.com/lucavance/minimoon/blob/main/docs/project_status.md).
Never overwrite an occupied registry version or treat an old host result as
acceptance of changed artifacts.

The separately authorized core `0.2.7` / UI `0.1.5` publication, including the
Rabbita/property-reset/package-governance follow-up, completed on 2026-10-15
from frozen commit `a74eb76`. Both CI jobs, local release gates, reviewed
archives and fresh registry consumers passed. Actual host evidence stays local
and is valid only for its exact fingerprint; unchanged fixtures retain matching
evidence, while changed bytes need renewed WeChat Developer Tools validation.
The procedure below records this completed publication. Occupied versions
remain immutable, and future publication requires separate authorization and
all release gates. The previous core `0.2.6` / UI `0.1.4` publication is complete.

<!-- minimoon:historical:end -->
Run `vp run --no-cache check:audit` separately from candidate validation. Its
[source audit policy](https://github.com/lucavance/minimoon/blob/main/docs/project_status.md#source-dependency-audit-policy)
documents the current no-exception policy and the historical braces advisory
withdrawal.

## Scoped publication exception

For the historical core `0.2.4` / UI `0.1.2` corrections, the user explicitly authorized this sequence:
complete local candidate checks, push the frozen candidate to `main`, wait for
both CI jobs on that exact commit, notify the user of their success, then
publish the authorized package versions without waiting for new WeChat host
validation. Publish core first, validate registry consumers, then publish UI
with its core `0.2.4` dependency. The user will validate both exact CI handoff
artifacts on another machine.
The notification does not require another approval before the already
authorized publication.

This exception changes the timing of this registry publication, not its
validation results. Tracked reports retain `status: "passed"`, `release: false`
and Developer Tools `pending`. No host evidence may be invented, copied from
another fingerprint or recorded without an actual pass. `verify --release`,
`check:all` and `check:mvp` keep their real-evidence requirements. Package
contents, consumers, source cleanliness and both CI jobs remain required.
The general host acceptance procedure below still applies before claiming
Skyline acceptance; future publications need their own authorization.

## Completed authorized release: 0.2.5 / 0.1.3

Completed on 2026-09-30; this authorization excludes later source changes.

The user explicitly authorized publication of core `0.2.5` followed by UI
`0.1.3` after the complete local candidate, both CI jobs for the frozen commit,
package archive review and fresh registry-consumer checks pass. The user has
reported successful WeChat Developer Tools validation for both
dependency-update fixture fingerprints, and the tool version and user-reported
results are recorded only in the local Git-ignored evidence files. Compare
those fingerprints with the versioned release candidate; changed output requires
renewed host validation. The regular `verify --release`,
`check:all` and `check:mvp` gates still apply; this authorization waives no
validation requirement.

## Freeze documentation and produce candidates

Complete the core English/Chinese READMEs, changelog, compatibility guidance and
this runbook before freezing the release commit. Keep current availability in the
repository-only [project status](https://github.com/lucavance/minimoon/blob/main/docs/project_status.md);
do not invent publication dates or real-host outcomes in package contents.

```bash
moon info
moon fmt --check
moon test --target native
moon test --target js
vp run --no-cache check:coverage
vp run --no-cache check:candidate
git diff --check
git status --short --branch
```

Review every generated interface and artifact change. On success,
`check:candidate` covers both fixtures and writes `status: "passed"`,
`release: false` and a
pending Developer Tools summary with no evidence reference. Candidate mode
ignores local evidence, so committed reports are reproducible. It does not
publish packages, create tags or manufacture host evidence.

For an external application, `minimoon verify <app> --candidate` is the
equivalent candidate verification command; it builds release bytes.
`--release` is the separate local evidence gate.

The archive gate checks the actual packaged files, documentation links, module
allowlists and native/JS consumers. It is not a registry-resolution test: local
workspace bindings cannot prove that a version is available in Mooncakes.
Record the reviewed archive content checksums before publication; ZIP timestamps
or compression metadata alone are not a source-content change.

The generator suite writes `_build/package-review/core.json` and `ui.json`
from the actual ZIPs, including the archive SHA-256, complete member inventory,
per-package compressed and uncompressed sizes, and the 20 largest compressed
files. Schema 2 sets `observationOnly: true` and removes the former `budget`
object. `status: passed` means inventory and byte accounting succeeded;
artifact size has no project-imposed ceiling. Re-run `vp run --no-cache check:candidate`
to refresh both. These ignored reports also appear in the primary CI job's
`minimoon-package-review-<commit>` artifact, retained for 14 days when available,
including after a failed gate. A partial failed run can contain only the
core report; it does not establish a passed UI package review.

Groups partition file payloads by source-package directory, documentation, or
root metadata. ZIP headers, directory records and other container overhead are
reported separately as `zipMetadataBytes`; do not add them to every group or
treat uncompressed source sizes as compressed ZIP consumption. Reports use sorted
paths and deterministic tie-breaking, with no timestamps or machine-local
paths. The inspected member paths must exactly match `moon package --list`;
missing, duplicate or unexpected members fail the gate. Core/UI size ceilings
and reserves were repository policy and have been removed; Mooncakes and WeChat
still apply their own service limits.
This size report is separate from registry resolution, consumer acceptance and
the fingerprint-bound Developer Tools evidence.

As observed with `moon 0.1.20260907`, packaging a nested module can
inherit its ancestor repository's `.moonignore`. In this repository the root
`/ui/` exclusion can make a direct UI package/publish operation produce an
empty 22-byte ZIP. Do not run `moon publish` from the checkout's `ui/` directory
or use `moon -C ui publish`.

The UI archive gate instead copies source into a temporary independent Git
root, runs the real `moon package`, checks the archive allowlist and required
files, and compiles consumers from the extracted package. Its reviewed output
is `_build/publish/lampclaw-minimoon_ui-0.2.1.zip`. The core candidate archive is
`_build/publish/lampclaw-minimoon-0.4.2.zip`. UI publication is outside this
archive extracted outside all Git and Moon workspace ancestors, after registry
core is available and consumers pass. A successful archive gate does not itself
publish either module. Previously published archives remain immutable.

After review, commit and push the complete candidate to the validation branch,
then require the `Test` job to pass for that
exact commit. Freeze the source SHA, toolchain versions, package contents and
both artifact fingerprints. A newer source commit requires its own CI result.
Notify the user with the successful CI link. For an explicitly authorized
publication, follow the ordered procedure once all gates pass without re-asking.
Do not create version tags or a GitHub Release as part of this workflow.

## Repository validation reference

These are framework-maintainer gates, separate from a user's application build.
After updating the pinned CLI install command in the current published package
section of project status, run `vp run docs:onboarding` to sync both README
languages and the quickstart. Verify the generated examples with `vp run --no-cache check:docs`.
`check:docs` validates links, mirrored READMEs, current facts, onboarding examples
and generated reports; `check:api` locks the core 0.3 root/HTTP/resources surface,
keeps additive core components/styles/testing snapshots, and compiles the frozen
core 0.2 consumer against the unpacked archive. UI 0.2 locks root/headless/theme/
resources/markdown snapshots and checks the pinned RUI symbol and Nova recipe
ledgers. The frozen core 0.1 consumer is historical.

`check:coverage` is independent of `check:candidate`. The latter also checks
warning-free compilation, generated stability, host simulation, performance and
package consumers. All these automated checks are distinct from `check:all` and
`check:mvp`, which additionally require the two fixtures' local host evidence.

Archive checks use `moon package --frozen --list` and inspect the actual ZIPs.
Core/UI package sizes are reported without repository size ceilings or reserves.
Only `scripts/bridge/weapp_tailwindcss_adapter.mjs` is maintained standalone
JavaScript; host code is MoonBit-owned and committed MiniApp JavaScript is generated.

## Validation temporary storage

`minimoon check` supervises a separate worker. Each invocation exclusively
creates a random `run-*` directory below `../.minimoon-check-tmp/`, relative to
the repository root. This keeps large unpacked packages and consumer builds
on the checkout's parent volume instead of a quota-limited system `/tmp`.
The base is deliberately outside the repository: nested consumers must not
inherit its `moon.work`. The default works without machine-specific paths in CI.

`MINIMOON_CHECK_TMPDIR` overrides the base with an absolute path or a path
relative to the repository. Choose an existing writable volume outside all
Moon workspaces. The supervisor creates missing base directories and logs the
exact run path. The inherited system `TMPDIR` does not override this default;
the worker and child tools receive the run path as `TMPDIR`, `TMP` and `TEMP`.
All repository-check fixtures use that owned run instead of async/fs's Linux
system-temp implementation. Standalone tooling unit tests still use their
small, individually cleaned system-temp fixtures.

The parent removes only its freshly created run after normal completion,
nonzero exit, worker crash or launch failure. API consumers also release their
directories immediately after success. Concurrent runs own separate paths;
cleanup does not follow fixture symlinks into shared dependencies. Existing
parent contents, older runs and legacy `/tmp/minimoon-*` files are never swept.
If the supervisor itself is forcibly killed or the machine stops, its run may
remain: confirm that no process uses the exact logged directory before manual
cleanup. This is not a general system-temp cleaner or a quota configuration.

Reports and performance samples remain in the repository's ignored `_build/`;
temporary-storage changes do not waive any gate or create real-host evidence.

## Independent CI bundles

| Artifact | Application | ZIP |
| --- | --- | --- |
| `minimoon-devtools-<commit>` | `examples/miniapp_draft_workbench` (nine routes / four native tabs) | `miniapp_draft_workbench-dist.zip` |
| `minimoon-ui-devtools-<commit>` | `ui/examples/showcase` (six pages) | `minimoon_ui_showcase-dist.zip` |

Each bundle contains its own:

- exact `dist/`, generated manifest, verify report, release summary and smoke
  checklist;
- `HANDOFF.json` with commit, application directory, artifact fingerprint,
  core/UI and Contract/ABI/protocol versions, toolchain (including global
  `vp` and its managed Bun backend) and required settings;
- `VALIDATION.md`, `SHA256SUMS`, the convenience ZIP and `ARCHIVE_SHA256`.

Run these commands in each downloaded bundle:

```bash
sha256sum --check --strict SHA256SUMS
sha256sum --check --strict ARCHIVE_SHA256
```

`SHA256SUMS` covers distributables, manifest, checklist, both reports and the
handoff/runbook files. `ARCHIVE_SHA256` covers the ZIP. Keep the bundle's
metadata beside its extracted `dist/`; the ZIP itself contains only `dist/`.

`HANDOFF.json` has `evidenceStatus: "pending-manual-devtools-validation"`.
The bundle contains no private project configuration or real-host evidence.
CI never reads, copies or uploads a Developer Tools evidence file.

The framework's v2 fingerprint is a separate raw-byte boundary: complete
distributables except `project.private.config.json`, plus the exact manifest
and smoke checklist. It includes WXSS, shared WXML, resources and ordered
application-specific `devtoolsChecks`.

## Real-host acceptance and local release gates

This procedure establishes actual host acceptance and is required for the
current publication. Historical exceptions do not supply host evidence.

1. Download both bundles from the frozen commit, verify hashes, versions and
   fingerprints, and import each unchanged `dist/`.
2. Complete every check in
   [Developer Tools validation](miniapp_devtools_validation.md) and each
   generated checklist in the Skyline simulator, physical-device preview and
   device debugging. Require a clean console.
3. Use the checkout for that commit and toolchain as the validation checkout.
   Its application artifacts must match the accepted bundle fingerprint before
   recording evidence; a local rebuild is acceptable only if those fingerprints
   remain identical. If they differ, test the new bytes before proceeding.
4. After each actual application pass, run `minimoon devtools record` for that
   application with the actual timestamp and tool version. Never copy or edit
   evidence JSON. Core evidence cannot authorize the UI fixture or vice versa.
5. In that checkout, run the two release verifications and aggregate gates:

```bash
minimoon verify examples/miniapp_draft_workbench --release
minimoon verify ui/examples/showcase --release
vp run --no-cache check:all
vp run --no-cache check:mvp
```

These commands rebuild. Require both local reports to pass release verification
and both fingerprints to remain the accepted ones. Changed generated bytes,
manifest or checklist require renewed host acceptance, even if public API
snapshots are unchanged.

After a real-host validation run, restore public reports before staging or
publication:

```bash
vp run --no-cache check:candidate
git diff --exit-code
git status --porcelain --untracked-files=all
```

The status output must be empty. Confirm the frozen HEAD, toolchain, module
contents and both fingerprints still match; the ignored evidence remains local
and must still match. The clean-worktree check alone does not prove that ignored
inputs or generated bytes match. Recheck candidate state before staging later
repository-only changes as well.

## Ordered local registry publication

Publication is an explicitly authorized local operator action, not a CI step.
Authenticate as the module owner; do not add registry credentials to CI.
Keep core `0.2.7` and UI `0.1.5` fixed throughout these
checks. Require current fingerprint-matched host evidence for both fixtures;
never modify an occupied registry version.

1. Confirm both target versions are unoccupied immediately before publication.
   Use the registry index and actual download GET; the download service's HEAD
   response does not reliably establish availability. Recheck
   the frozen commit, successful CI jobs, reviewed core archive contents,
   toolchain versions and both fingerprints. Run `vp run --no-cache check:candidate`,
   then `git diff --exit-code` and `git status --porcelain --untracked-files=all`;
   require a clean worktree and unchanged package contents. A source change
   requires a new candidate and CI run. Notify the user when the Test job passes.
2. Publish core from the clean validation checkout:

```bash
moon publish --frozen
```

   This command has previously stopped before upload because its freshly
   extracted self-check needed dependency installation. If the current toolchain
   reports that exact failure, confirm no upload occurred and the reviewed
   source/package contents and dependency versions are unchanged. Ordinary
   `moon publish` from the same checkout may then complete the normal self-check.
   Never use this fallback for a source-check failure or dependency drift.
   If an upload result is ambiguous, query the registry before retrying.
3. Wait until Mooncakes resolves core `0.2.7`. In a fresh temporary directory
   outside this repository and every ancestor `moon.work`, install the registry
   CLI into a temporary binary directory:

```bash
moon install --bin <temporary-bin> lampclaw/minimoon/cmd/minimoon@0.2.7
<temporary-bin>/minimoon --version
<temporary-bin>/minimoon init <temporary-app>
```

   Do not pass `--minimoon-root`. Confirm the exact CLI version and absence of
   local overrides. Run `moon update`, inspect the resolved graph, execute
   `vp install`, and check/test the JS-only Starter. Build and run
   `verify --candidate`, exercise the README first edit, and validate an
   application-enabled consumer with a foreground interval and an independent
   native/JS core consumer. Exercise verification with a custom configuration
   filename and nested output directory.
   Test with vp-managed tools and no independently installed Bun. Compare the
   downloaded core inventory and file hashes against the reviewed archive;
   ZIP metadata alone is not a source-content difference.
4. Upgrade a Starter created by registry CLI `0.2.5` to CLI/core `0.2.7`.
   Follow the upgrade guide and preserve application logic, configuration,
   styles and private settings.
   Check/test, build, verify and repeat the build to establish deterministic
output. Old CLI archives remain unchanged. Extract the reviewed UI `0.1.5`
ZIP outside every Git and Moon workspace ancestor. Check the extracted
module and consumers against registry core `0.2.7`, then publish from that
   directory using the same self-check rules as core. Do not publish from the
   repository's `ui/` directory.
5. Create a registry-only consumer declaring core `0.2.7` and UI `0.1.5`.
   Confirm those resolved versions and UI's core `0.2.7` declaration.
   Import root, headless and theme for native/JS behavior checks; exercise
   resources through the native build provider, not application JavaScript.
   Build and verify a candidate, reject unknown resources without corrupting
prior artifacts, and test deterministic rebuilding. Compare downloaded core
and UI contents to their reviewed ZIPs. Upgrade a separate core `0.2.5` /
UI `0.1.3` application to the new pair, preserving business source and private
   settings; rerun its build and candidate checks.
6. Only after both publications and all fresh consumers pass, record the actual source SHA,
   publication date, CI result, registry links and package content checks in
   repository-only `docs/project_status.md`. Keep generated reports in candidate
   state and describe the local fingerprint-bound host evidence accurately.
   Commit and push the status
   update and require its CI to pass. Do not modify already published contents.

If a publication or consumer check fails, report the exact partial state.
Query the registry before retrying an ambiguous upload. Do not automatically
yank a package or overwrite its version. An unpublished UI fix requires a new
frozen candidate and CI; fixes to published contents require a new version and
validation cycle. Real-host timestamps, tool versions, notes and outcomes remain
local; no evidence file belongs in a commit or CI attachment.

## Source-only drift

MoonBit release minification can change when blocks move between source files.
Equal interfaces and passing tests establish source/API equivalence, not
identical generated bytes. Every changed artifact fingerprint requires its own
real-host acceptance; never restore old generated bytes merely to retain
evidence.
