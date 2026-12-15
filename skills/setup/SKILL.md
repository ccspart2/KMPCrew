---
name: setup
description: Set up KMPCrew in the current Kotlin Multiplatform repo — check Claude Design (Artifacts), detect modules, targets, UI per target and the build/test command for each, offer the audited KMPCrew skill pack, audit and route installed skills, choose models, backlog, base branch and where records live, and scaffold docs/kmpcrew/. Re-run with --skills or --targets to refresh one step.
disable-model-invocation: true
argument-hint: "[--skills] [--targets]"
allowed-tools: Read, Write, Edit, Bash, Grep, Glob, AskUserQuestion, Artifact
---

# /kmpcrew:setup

You are running KMPCrew's setup for the repository in the current working directory. The plugin root
is `${CLAUDE_PLUGIN_ROOT}`; templates are in `${CLAUDE_PLUGIN_ROOT}/templates/`. State goes to
`docs/kmpcrew/`. Work through the steps in order. `--skills` runs steps 3 and 4; `--targets`
runs step 2 only. Ask with AskUserQuestion; never guess a choice the user should make.

If `docs/kmpcrew/config.json` exists, this is a re-run: show the current values and let the user keep
or change each. Never overwrite an existing state file without asking per file.

## Step 0: Conflicting process instructions

Before adding a process, look for one that is already there and would contradict it:

- workflow documents in the repo (for example `docs/development/`, `ORCHESTRATION.md`, an "agents" or
  "workflow" section in `CLAUDE.md`), and plan or design-doc conventions in `CLAUDE.md`;
- project memory for this repo in `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/<this path with / replaced by ->/memory/`.

List anything that conflicts with KMPCrew (who writes code, where plans go, which design tool, which
handoff files) and tell the user. Do not edit memory or those documents; offer the specific edits and
let the user decide. Record the outcome in `STATUS.md`'s open questions.

## Step 1: Claude Design (Artifacts)

The Designer works in Claude Design through the Artifact tool. Check it is usable: list the artifact
types (`action: "list"`, `scope: "types"`) and look for **Design System** and **Design**.

- Both present → record `design.available: true`.
- Tool missing or types absent → record `false` and explain that the Designer will work spec-only
  (markdown specs, ASCII layouts) until it is available.

If the project already has a design-system document (`docs/DESIGN.md` or similar), ask whether it
becomes the mirror (`design.mirror` points at it, no copy) or whether KMPCrew starts its own. **Never
create a second copy of an existing design system.**

## Step 2: Project profile

Detect from the repo and write `docs/kmpcrew/profile.md` from the template. Report anything you could
not determine as "unknown" and ask, rather than guessing.

- **Modules**: `settings.gradle(.kts)` includes. A KMP module applies `org.jetbrains.kotlin.multiplatform`
  (`kotlin("multiplatform")` or a catalog alias).
- **Targets per module**: `androidTarget()` or the `com.android.kotlin.multiplatform.library` plugin's
  `androidLibrary {}`; `iosX64`/`iosArm64`/`iosSimulatorArm64`; `jvm(…)` (desktop); `wasmJs`; `js`;
  any other native target.
- **UI per target**: Compose Multiplatform (`org.jetbrains.compose`) and where its entry points are;
  for iOS, read the Xcode app: `ComposeUIViewController`/`MainViewController` → Compose Multiplatform;
  SwiftUI views driving shared ViewModels → SwiftUI. **Confirm with the user.**
- **Interop**: SKIE, KMP-NativeCoroutines, Swift export, CocoaPods or SPM integration, framework name.
- **Stack**: DI (Koin, kotlin-inject, manual, Hilt in androidMain), navigation, persistence (Room KMP,
  SQLDelight, DataStore), networking (Ktor engines), resources (Compose Multiplatform `Res`).
- **Theme locations**: the Compose theme package and, for SwiftUI, the Swift theme files. These are the
  only places raw colour and dimension values may live; record the path fragments for
  `standard-checks.sh --theme`.
- **Build and test commands per target.** List the real test tasks with
  `./gradlew :<module>:tasks --all -q | grep -E '^[A-Za-z0-9]+Tests?\b'` (for example `jvmTest`,
  `testDebugUnitTest`, `testAndroidHostTest`, `iosSimulatorArm64Test`, `wasmJsBrowserTest`) and the
  build task per target. Write each test command with Gradle's `--rerun` after the task so results are
  never served from cache, and the XML results directory for each. For iOS also record the
  `xcodebuild` build command (`xcodebuild -list` gives the scheme) and the simulator device to use.
- **Host tools**: OS, JDK, Xcode (`xcodebuild -version`), simulators (`xcrun simctl list devices
  available`), Android SDK, emulators (`emulator -list-avds`), `adb`. A declared target the host cannot
  build is recorded as such, not dropped.
- **Test baseline**: if the user agrees, run every test command and count per target from the XML;
  otherwise record "unverified".
- **Base branch**: `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`), else ask.

**Greenfield** (no KMP project yet): ask for app name, package, targets, UI per target, DI, navigation,
persistence, and the domain invariants for `PRODUCT.md`. Do not generate the project; that is the
Coder's job from an approved plan.

## Step 3: The KMPCrew skill pack

`${CLAUDE_PLUGIN_ROOT}/reference/skill-pack.md` lists audited, commit-pinned skill packs served by the
`kmpcrew` marketplace. Each one loads only its listed skills, never upstream agents, hooks, commands
or MCP servers. Read that file, then:

1. Pick the entries whose **Condition** fits the profile from step 2 (SwiftUI only for a SwiftUI iOS
   UI, web entries only for a web target, Android entries only when Android is declared). Never offer
   the opt-in `kotlin-migrations` here.
2. Show them in one table (entry, what it adds, condition, always-on token cost from
   `claude plugin details <entry>@kmpcrew` when available) and ask which to install. Default: all that
   fit. Say that each was audited and pinned, and that the user can read the audit in that file.
3. Install the chosen ones at project scope: `claude plugin install <entry>@kmpcrew --scope project`.
   If the `kmpcrew` marketplace is not registered, ask before adding it
   (`claude plugin marketplace add ccspart2/KMPCrew`). Report each result; never retry a failure
   silently. New skills become available to sessions after `/reload-plugins` or a restart; routing in
   step 4 reads them from disk and does not need that.
4. Record what was installed, with each pinned commit, in `skills.md`'s "Installed from the KMPCrew
   skill pack" table.

## Step 4: Skills discovery and routing

Scan for `SKILL.md` files and read each one's `name` and `description` (and the first 20 lines when
the description is thin):

1. `.claude/skills/*/SKILL.md` (project)
2. `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/*/SKILL.md` (user; the config directory may not be `~/.claude`)
3. Installed plugins: `claude plugin list`, then each plugin's `skills/*/SKILL.md`. Skip KMPCrew's own.

Verify each one on disk; do not route a skill you only saw in a listing.

**Pack skills** (installed from the `kmpcrew` marketplace): start from the suggested routing in
`${CLAUDE_PLUGIN_ROOT}/reference/skill-pack.md`, dropping rows for skills not installed.

**Every other skill** was not audited by KMPCrew. Before proposing a route, run
`${CLAUDE_PLUGIN_ROOT}/scripts/audit-skills.sh <skill folder>` and read its hits. A skill that
installs its own workflow (edits `CLAUDE.md`/`AGENTS.md`, writes its own design-system or decision
files, installs scripts, hooks or CI, spawns agents, fetches rules at run time, tells the agent not
to ask) goes to **Not routed** with that reason, unless the user explicitly wants it. Report plugins
that ship agents, hooks or MCP servers next to KMPCrew's (`claude plugin details <plugin>`); they can
act outside routing, so the user should know they are there.

Propose routes by signal, then let the user decide:

| Signals | Route to |
|---|---|
| kotlin, coroutines, flow, compose, gradle, testing, debugging, android | Coder, QA |
| kmp, multiplatform, commonMain, expect/actual, boundaries, compose multiplatform, cmp | Coder, QA (platform angle) |
| swift, swiftui, ios, xcode, uikit | Coder, QA, only when the iOS UI or interop is Swift |
| ktor, koin, room, sqldelight, datastore, coil, serialization, paging | Coder, QA, almost always **on demand** |
| material, m3, design, ux, accessibility, typography, colour, motion | Designer (and QA for token and accessibility skills) |
| architecture, modularization, planning, boundaries | Orchestrator, QA |
| anything else | ask; default Not routed |

Then assign a **tier**, which matters more than the agent:

- **Always** (read in full every session): only skills that apply to **every kind of item** this
  project will produce. At most **three per agent**, each with the reason it earned the slot. Test:
  *name an item where reading it would not change a line.* If you can, it is On demand. A UI-toolkit
  skill fails in any project with pure-logic items; a library skill always fails.
- **On demand**: everything else, with a one-line **trigger** ("when the diff touches Ktor",
  "when code crosses into Swift").
- **Not routed**: irrelevant here, with the reason, so a re-run does not re-propose it.

Prefer a skill's own stated trigger over your keyword guess. Say once that tiers control full reads
only: every installed skill's description is loaded every session regardless of routing.

Show the three tables, let the user move rows, and write `docs/kmpcrew/skills.md` from the template.

## Step 5: Choices

Ask, with defaults pre-selected:

1. **Models**: Orchestrator opus, Designer opus, Coder sonnet, QA opus. Reviewing on the Coder's tier defeats the gate.
2. **Backlog**: `file` (`docs/kmpcrew/BACKLOG.md` with an Inbox; ask the id prefix and record it as
   `backlog.itemPrefix`) or `github` (offer only if `gh auth status` succeeds; record `backlog.repo`
   as `owner/repo`; ids are issue numbers).
3. **Records**: commit `docs/kmpcrew/` (default; plans, specs and reports travel with the code) or keep
   it local. Local means the records reach no teammate and die with the checkout; say so.
4. **Plan location**: if `CLAUDE.md` already prescribes one (for example
   `docs/implementation-plan-issue-[N].md`), offer it as `paths.plan` so plans are never written twice.
5. **Write guard**: keep enabled (default) or disable.

## Step 6: Scaffold

Copy from the templates into `docs/kmpcrew/`, never overwriting without asking:
`config.json` (filled from steps 1–5), `STATUS.md`, `skills.md`, `profile.md`, `PRODUCT.md` (seed the
Non-negotiables with the defaults plus the domain invariants gathered, and keep only the
accessibility lines for the platforms the project declares), the design mirror if it does not exist
and is not an existing document (`DESIGN.md`), `BACKLOG.md` (file backlog only). Create `items/` with a
`.gitkeep`, and `docs/screenshots/.gitkeep`.

Do **not** copy `templates/item/*`, `NEXT_PROMPT.md`, `RESULTS.md` or `DESIGN_BRIEF.md`: they are
shapes the agents fill per item. A bare template sitting in `items/` is a file no agent owns.

Add to `.gitignore` if not present:

```
docs/kmpcrew/DESIGN_BRIEF.md
docs/kmpcrew/NEXT_PROMPT.md
docs/kmpcrew/RESULTS.md
docs/kmpcrew/.stage
```

(and `docs/kmpcrew/` itself if the user chose local records). Write `docs/kmpcrew/.stage` containing `idle`.

## Step 7: Report

Summarize: Claude Design availability, conflicts found in step 0, pack entries installed (and that
`/reload-plugins` makes them live), skills routed to whom and any rejected by the audit, modules,
targets and UI per target, the host's gaps (for example "iOS declared, no Xcode"), the test baseline,
the choices, and the files created. Next step: bring an item to `/kmpcrew:plan`, or `/kmpcrew:design`
if there is no design system yet. Do not commit.
