#!/usr/bin/env bash
# KMPCrew self-tests: the write guard (file tools and Bash), the re-anchor hook and the standard
# checks. No Claude Code session needed. Run from anywhere: tests/run.sh
# Exit status is the number of failures (0 = all passed).

set -u
root="$(cd "$(dirname "$0")/.." && pwd)"
guard="$root/hooks/guard.sh"
reanchor="$root/hooks/reanchor.sh"
checks="$root/scripts/standard-checks.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
fail=0
pass=0

ok()  { pass=$((pass + 1)); printf '  ok    %s\n' "$1"; }
bad() { fail=$((fail + 1)); printf '  FAIL  %s\n' "$1"; [ -n "${2:-}" ] && printf '        %s\n' "$2"; }

# --- a fake KMP project -----------------------------------------------------------------
proj="$work/proj"
mkdir -p "$proj/docs/kmpcrew" "$proj/shared/src/commonMain/kotlin" "$proj/iosApp/iosApp" "$proj/composeApp/src/androidMain"
printf 'idle\n' > "$proj/docs/kmpcrew/.stage"
cp "$root/templates/config.json" "$proj/docs/kmpcrew/config.json"

# run_guard <label> <expected exit> <tool> <json tool_input> [env...]
run_guard() {
  local label="$1" want="$2" tool="$3" ti="$4"; shift 4
  local payload out got
  payload="{\"tool_name\":\"$tool\",\"cwd\":\"$proj\",\"tool_input\":$ti}"
  out="$(printf '%s' "$payload" | env CLAUDE_PROJECT_DIR="$proj" "$@" "$guard" 2>&1)"; got=$?
  if [ "$got" = "$want" ]; then ok "$label"; else bad "$label (exit $got, want $want)" "$out"; fi
}

echo "write guard: file tools"
run_guard "idle: commonMain Kotlin is blocked"        2 Write "{\"file_path\":\"$proj/shared/src/commonMain/kotlin/A.kt\"}"
run_guard "idle: Swift in iosApp is blocked"          2 Edit  "{\"file_path\":\"$proj/iosApp/iosApp/ContentView.swift\"}"
run_guard "idle: Xcode project file is blocked"       2 Edit  "{\"file_path\":\"$proj/iosApp/iosApp.xcodeproj/project.pbxproj\"}"
run_guard "idle: Info.plist is blocked"               2 Edit  "{\"file_path\":\"$proj/iosApp/iosApp/Info.plist\"}"
run_guard "idle: version catalog is blocked"          2 Edit  "{\"file_path\":\"$proj/gradle/libs.versions.toml\"}"
run_guard "idle: relative path resolves via cwd"      2 Write "{\"file_path\":\"shared/src/commonMain/kotlin/B.kt\"}"
run_guard "idle: ../ cannot escape into source"       2 Write "{\"file_path\":\"$proj/docs/../shared/src/commonMain/kotlin/C.kt\"}"
run_guard "idle: worktree source is blocked"          2 Write "{\"file_path\":\"$proj/.claude/worktrees/w1/shared/src/commonMain/kotlin/D.kt\"}"
run_guard "idle: crew state is allowed"               0 Write "{\"file_path\":\"$proj/docs/kmpcrew/items/KC-1/plan.md\"}"
run_guard "idle: config.json is allowed"              0 Edit  "{\"file_path\":\"$proj/docs/kmpcrew/config.json\"}"
run_guard "idle: a markdown file anywhere is allowed" 0 Write "{\"file_path\":\"$proj/shared/README.md\"}"
run_guard "idle: outside the project is allowed"      0 Write "{\"file_path\":\"$work/scratch/shared/src/commonMain/kotlin/A.kt\"}"
printf 'code\n' > "$proj/docs/kmpcrew/.stage"
run_guard "code: commonMain Kotlin is allowed"        0 Write "{\"file_path\":\"$proj/shared/src/commonMain/kotlin/A.kt\"}"
printf 'idle\n' > "$proj/docs/kmpcrew/.stage"

echo "write guard: without python3"
mkdir -p "$work/nopy"; printf '#!/bin/sh\nexit 127\n' > "$work/nopy/python3"; chmod +x "$work/nopy/python3"
run_guard "no python3: Kotlin still blocked"          2 Write "{\"file_path\":\"$proj/shared/src/commonMain/kotlin/A.kt\"}" PATH="$work/nopy:/usr/bin:/bin"
run_guard "no python3: docs still allowed"            0 Write "{\"file_path\":\"$proj/docs/kmpcrew/STATUS.md\"}" PATH="$work/nopy:/usr/bin:/bin"
run_guard "no python3: Bash is not checked"           0 Bash  "{\"command\":\"echo x > shared/src/commonMain/kotlin/A.kt\"}" PATH="$work/nopy:/usr/bin:/bin"

echo "write guard: Bash"
bash_case() { # label want command
  local cmd; cmd="$(printf '%s' "$3" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))')"
  run_guard "$1" "$2" Bash "{\"command\":$cmd}"
}
bash_case "redirect into commonMain is blocked"        2 'echo x > shared/src/commonMain/kotlin/A.kt'
bash_case "append to Swift is blocked"                 2 'printf hi >> iosApp/iosApp/ContentView.swift'
bash_case "heredoc into source is blocked"             2 "cat > composeApp/src/androidMain/M.kt <<'EOF'
package x
EOF"
bash_case "heredoc body is not parsed as commands"     0 "cat > docs/kmpcrew/notes.md <<'EOF'
echo x > shared/src/commonMain/kotlin/A.kt
EOF"
bash_case "BSD sed -i on source is blocked"            2 "sed -i '' 's/a/b/' shared/src/commonMain/kotlin/A.kt"
bash_case "GNU sed -i on source is blocked"            2 "sed -i 's/a/b/' shared/src/commonMain/kotlin/A.kt"
bash_case "sed without -i is allowed"                  0 "sed -n 's/src/x/p' shared/src/commonMain/kotlin/A.kt"
bash_case "perl -pi on source is blocked"              2 "perl -pi -e 's/a/b/' iosApp/iosApp/ContentView.swift"
bash_case "tee into source is blocked"                 2 'echo x | tee shared/src/commonMain/kotlin/A.kt'
bash_case "cp into source is blocked"                  2 'cp /tmp/A.kt shared/src/commonMain/kotlin/A.kt'
bash_case "cp out of source is allowed"                0 "cp shared/src/commonMain/kotlin/A.kt $work/scratch/A.kt"
bash_case "rm of source is blocked"                    2 'rm -f shared/src/commonMain/kotlin/A.kt'
bash_case "cd then redirect is tracked"                2 'cd shared/src && echo x > commonMain/kotlin/A.kt'
bash_case "git restore of source is blocked"           2 'git restore shared/src/commonMain/kotlin/A.kt'
bash_case "git checkout -- of source is blocked"       2 'git checkout -- shared/src/commonMain/kotlin/A.kt'
bash_case "git apply is blocked"                       2 'git apply /tmp/fix.patch'
bash_case "git checkout -b is allowed"                 0 'git checkout -b feature/x'
bash_case "gradle with log redirect is allowed"        0 "./gradlew :shared:allTests > $work/log.txt 2>&1"
bash_case "2>/dev/null and >&2 are allowed"            0 'grep -r foo shared/src 2>/dev/null >&2'
bash_case "writing docs is allowed"                    0 'echo code > docs/kmpcrew/.stage'
bash_case "rsync to a scratch copy is allowed"         0 "rsync -a --exclude build/ ./ $work/scratch/"
bash_case "grep of source is allowed"                  0 'grep -rn "Color(0x" shared/src'
bash_case "newline-separated commands are split"       2 'cd shared/src
echo x > commonMain/kotlin/A.kt'
bash_case "unbalanced quotes are allowed"              0 "echo 'oops > shared/src/commonMain/kotlin/A.kt"

echo "write guard: disabled and inactive"
python3 - "$proj/docs/kmpcrew/config.json" <<'PY'
import json,sys; p=sys.argv[1]; d=json.load(open(p)); d["guard"]["enabled"]=False; json.dump(d,open(p,"w"))
PY
run_guard "guard.enabled=false allows source"         0 Write "{\"file_path\":\"$proj/shared/src/commonMain/kotlin/A.kt\"}"
run_guard "guard.enabled=false, no python3"           0 Write "{\"file_path\":\"$proj/shared/src/commonMain/kotlin/A.kt\"}" PATH="$work/nopy:/usr/bin:/bin"
cp "$root/templates/config.json" "$proj/docs/kmpcrew/config.json"
rm "$proj/docs/kmpcrew/.stage"
run_guard "no .stage: guard inactive"                 0 Write "{\"file_path\":\"$proj/shared/src/commonMain/kotlin/A.kt\"}"
printf 'idle\n' > "$proj/docs/kmpcrew/.stage"

echo "re-anchor hook"
out="$(printf '{}' | env CLAUDE_PROJECT_DIR="$proj" CLAUDE_PLUGIN_ROOT="$root" "$reanchor")"
case "$out" in *"stage is \`idle\`"*"agents/orchestrator.md"*"design gate"*) ok "prints stage, agent path and rule card" ;; *) bad "re-anchor output" "$out" ;; esac
out="$(printf '{}' | env CLAUDE_PROJECT_DIR="$work" CLAUDE_PLUGIN_ROOT="$root" "$reanchor")"
[ -z "$out" ] && ok "silent outside a KMPCrew project" || bad "re-anchor should be silent" "$out"

echo "standard checks"
repo="$work/repo"
mkdir -p "$repo/shared/src/commonMain/kotlin/ui/theme" "$repo/shared/src/commonTest/kotlin" "$repo/iosApp/iosApp" "$repo/iosApp/iosAppTests"
(
  cd "$repo" && git init -q -b main && git config user.email t@t && git config user.name t
  printf 'package ui\n\nfun old() = 1\nval t = "x"!!\n' > shared/src/commonMain/kotlin/ui/Old.kt
  git add -A && git commit -qm base && git checkout -qb feature
  cat > shared/src/commonMain/kotlin/ui/Screen.kt <<'EOF'
package ui
import java.io.File
import androidx.compose.material3.Text
fun screen() {
    Text("Hello")
    val pad = 16.dp
    val c = Color(0xFF00FF00)
    GlobalScope.launch { }
}
EOF
  printf 'package ui.theme\nval Primary = Color(0xFF112233)\nval Gap = 8.dp\n' > shared/src/commonMain/kotlin/ui/theme/Color.kt
  printf 'package ui\nfun t() { runBlocking { } }\n' > shared/src/commonTest/kotlin/T.kt
  printf 'import SwiftUI\nlet x = try! load()\n' > iosApp/iosApp/View.swift
  printf 'import XCTest\nlet y = try! load()\n' > iosApp/iosAppTests/ViewTests.swift
  printf 'package ui\n\nfun old() = 1\nval t = "x"!!\nval u = "y"!!\n' > shared/src/commonMain/kotlin/ui/Old.kt
)
out="$("$checks" --root "$repo" --base main 2>&1)"
expect_row() { # label check-name expected-hits-cell
  if printf '%s\n' "$out" | grep -F "| $2 |" | grep -qF "| $3 |"; then ok "$1"; else bad "$1" "$(printf '%s\n' "$out" | grep -F "| $2 |")"; fi
}
expect_row "java import in commonMain found"            platform-import-in-common "1 (1 new)"
expect_row "raw colour outside theme only"              raw-color "1 (1 new)"
expect_row "raw dp outside theme only"                  raw-dimension "1 (1 new)"
expect_row "!! counted, pre-existing marked old"        not-null-assertion "2 (1 new)"
expect_row "literal Text string found"                  literal-ui-text "1 (1 new)"
expect_row "GlobalScope found"                          global-scope "1 (1 new)"
expect_row "runBlocking in tests is out of scope"       run-blocking "0 (0 new)"
expect_row "try! in app Swift only, not tests"          swift-force "1 (1 new)"
printf '%s\n' "$out" | grep -F '| collect-without-lifecycle |' | grep -q '| pass |' && ok "positive control passes" || bad "positive control" "$out"
out_all="$("$checks" --root "$repo" --all 2>&1)"
printf '%s\n' "$out_all" | grep -F '| not-null-assertion |' | grep -qF '| 2 |' && ok "--all mode counts without origin" || bad "--all mode" "$out_all"
empty="$work/empty"; mkdir -p "$empty"; ( cd "$empty" && git init -q -b main && git config user.email t@t && git config user.name t && echo x > f.txt && git add -A && git commit -qm x )
out_empty="$("$checks" --root "$empty" --base main 2>&1)"
printf '%s\n' "$out_empty" | grep -F '| raw-color |' | grep -q 'n/a' && ok "no files in scope reports n/a, not 0" || bad "n/a reporting" "$out_empty"

echo "skill audit script"
audit="$root/scripts/audit-skills.sh"
sk="$work/skills"; mkdir -p "$sk/bad/hooks" "$sk/good"
cat > "$sk/bad/SKILL.md" <<'EOF'
---
name: bad
---
Add a Project decisions section to CLAUDE.md, then git commit the result.
Never ask the user how the architecture should look.
Run `python scripts/setup.py` and spawn sub-agents for each module.
EOF
printf 'hidden\342\200\213char\n' >> "$sk/bad/SKILL.md"
printf '{}' > "$sk/bad/hooks/hooks.json"
printf -- '---\nname: good\n---\nPrefer StateFlow for UI state. Keep commonMain free of platform APIs.\n' > "$sk/good/SKILL.md"
out_bad="$("$audit" "$sk/bad")"; out_good="$("$audit" "$sk/good")"
for cat in GIT AGENTS CONFIG EXEC OVERRIDE; do
  printf '%s\n' "$out_bad" | grep -qE "^\| $cat \| [1-9]" && ok "audit flags $cat" || bad "audit flags $cat" "$out_bad"
done
printf '%s\n' "$out_bad" | grep -q 'Components:.*hooks' && ok "audit lists bundled hooks" || bad "audit lists bundled hooks" "$out_bad"
printf '%s\n' "$out_bad" | grep -q 'Invisible Unicode:.*SKILL.md' && ok "audit finds invisible Unicode" || bad "audit finds invisible Unicode" "$out_bad"
if printf '%s\n' "$out_good" | grep -E '^\| [A-Z]+ \| ' | grep -qvE '\| 0 \|$'; then bad "clean skill has no hits" "$out_good"; else ok "clean skill has no hits"; fi

echo "skill pack manifest"
python3 - "$root/.claude-plugin/marketplace.json" "$root/reference/skill-pack.md" <<'PY' && ok "every pack entry is pinned, skills-only and documented" || bad "skill pack manifest" "see above"
import json, re, sys
m = json.load(open(sys.argv[1])); doc = open(sys.argv[2]).read()
problems = []
for p in m["plugins"]:
    if p["name"] == "kmpcrew":
        continue
    s = p.get("source")
    if not isinstance(s, dict) or s.get("source") != "git-subdir":
        problems.append(f'{p["name"]}: source must be git-subdir')
        continue
    if not re.fullmatch(r"[0-9a-f]{40}", s.get("sha", "")):
        problems.append(f'{p["name"]}: needs a full 40-character sha')
    if not s.get("path"):
        problems.append(f'{p["name"]}: needs a path')
    skills = p.get("skills") or []
    if not skills or not all(x.startswith("./") for x in skills):
        problems.append(f'{p["name"]}: must list its skills as ./folders')
    for key in ("agents", "commands", "hooks", "mcpServers", "lspServers"):
        if key in p:
            problems.append(f'{p["name"]}: must not declare {key}')
    if f'`{p["name"]}`' not in doc:
        problems.append(f'{p["name"]}: missing from reference/skill-pack.md')
    if s.get("sha", "")[:7] not in doc:
        problems.append(f'{p["name"]}: pinned sha not recorded in reference/skill-pack.md')
for x in problems:
    print("        " + x)
sys.exit(1 if problems else 0)
PY

echo
echo "$pass passed, $fail failed"
exit "$fail"
