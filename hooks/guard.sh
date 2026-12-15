#!/usr/bin/env bash
# KMPCrew write guard (PreToolUse on Write, Edit, MultiEdit, NotebookEdit and Bash).
#
# Blocks changes to application source inside the project unless docs/kmpcrew/.stage says `code`.
# Inactive until setup creates .stage, and when config.json has "guard": { "enabled": false }.
# Exit 0 = allow. Exit 2 = block (stderr is shown to the model).
#
# It is a backstop against slips, not a sandbox: anything that can write docs/kmpcrew/.stage can open it.
#
# File tools work with or without python3 (sed fallback). Bash commands are parsed by
# bash_targets.py and need python3; without it, Bash commands are not checked.

set -u
input="$(cat)"
project="${CLAUDE_PROJECT_DIR:-$PWD}"
project="${project%/}"
state="$project/docs/kmpcrew"
stage_file="$state/.stage"
config="$state/config.json"
here="$(cd "$(dirname "$0")" && pwd)"

[ -f "$stage_file" ] || exit 0
stage="$(tr -d '[:space:]' < "$stage_file")"
[ "$stage" = "code" ] && exit 0

have_python=0
if command -v python3 >/dev/null 2>&1 && python3 -c '' >/dev/null 2>&1; then
  have_python=1
fi

# --- guard.enabled -----------------------------------------------------------
if [ -f "$config" ]; then
  if [ "$have_python" = 1 ]; then
    enabled="$(python3 -c 'import json,sys; print(str(json.load(open(sys.argv[1])).get("guard",{}).get("enabled",True)).lower())' "$config" 2>/dev/null || echo true)"
  elif tr -d ' \n\t\r' < "$config" | grep -q '"guard":{[^}]*"enabled":false'; then
    enabled=false
  else
    enabled=true
  fi
  [ "$enabled" = "false" ] && exit 0
fi

# --- read a top-level or tool_input string field ------------------------------
field() { # $1 = key; prints the first matching string value
  if [ "$have_python" = 1 ]; then
    printf '%s' "$input" | python3 -c 'import json,sys
try:
    d=json.load(sys.stdin); k=sys.argv[1]
    v=d.get(k) if k in ("tool_name","cwd") else d.get("tool_input",{}).get(k)
    print(v if isinstance(v,str) else "")
except Exception: print("")' "$1" 2>/dev/null
  else
    printf '%s' "$input" | tr -d '\n' | sed -nE "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"([^\"]*)\".*/\\1/p"
  fi
}

tool="$(field tool_name)"
cwd="$(field cwd)"; [ -n "$cwd" ] || cwd="$project"

normalize() { # $1 = path; prints an absolute, normalised path
  local p="$1"
  case "$p" in "~"/*) p="$HOME/${p#"~/"}" ;; esac
  case "$p" in /*) ;; *) p="$cwd/$p" ;; esac
  if [ "$have_python" = 1 ]; then
    python3 -c 'import os,sys; print(os.path.normpath(sys.argv[1]))' "$p"
  else
    printf '%s\n' "$p"
  fi
}

is_source() { # $1 = absolute path; succeeds when it is protected application source
  local rel
  case "$1" in
    "$project"/*) rel="${1#"$project"/}" ;;
    *) return 1 ;;                                   # outside the project: scratch copies, /tmp
  esac
  case "$rel" in
    .claude/worktrees/*/*) rel="${rel#.claude/worktrees/*/}" ;;  # a worktree is still source
  esac
  case "$rel" in
    docs/*|.claude/*|*.md) return 1 ;;               # crew state, docs, screenshots, settings
  esac
  case "$rel" in
    *.kt|*.kts|*.java|*.swift|*.m|*.mm|*.h|\
    *.gradle|*.pro|*.xml|*.toml|*.properties|*.plist|*.pbxproj|*.xcconfig|*.entitlements|\
    *.storyboard|*.xib|*.strings|*.stringsdict|*.xcstrings|*.podspec|*.sq|*.sqm|\
    Podfile|Podfile.lock|*/Podfile|Package.swift|*/Package.swift|Package.resolved|\
    gradlew|gradlew.bat|gradle/*|src/*|*/src/*|*.xcodeproj/*|*.xcworkspace/*|*.xcassets/*|\
    */composeResources/*)
      return 0 ;;
  esac
  return 1
}

block() { # $1 = what was blocked
  echo "KMPCrew write guard: the stage is '$stage', and only the Coder (stage 'code') may change application source. Blocked: $1. Route the change through /kmpcrew:plan and the Coder, or disable the guard in docs/kmpcrew/config.json." >&2
  exit 2
}

# --- Bash ---------------------------------------------------------------------
if [ "$tool" = "Bash" ]; then
  [ "$have_python" = 1 ] || exit 0
  targets="$(printf '%s' "$input" | python3 "$here/bash_targets.py" 2>/dev/null)" || exit 0
  hits=""
  while IFS= read -r t; do
    [ -n "$t" ] || continue
    case "$t" in
      "?"*) hits="${hits:+$hits, }${t#?}" ;;           # a writer whose targets cannot be known
      *) is_source "$t" && hits="${hits:+$hits, }${t#"$project"/}" ;;
    esac
  done <<EOF
$targets
EOF
  [ -n "$hits" ] && block "$hits"
  exit 0
fi

# --- File tools -----------------------------------------------------------------
path="$(field file_path)"
[ -n "$path" ] || path="$(field notebook_path)"
if [ -z "$path" ]; then
  echo "KMPCrew write guard: could not read a file path from the $tool input, so this write was NOT checked. Report this with the tool name." >&2
  exit 0
fi

abs="$(normalize "$path")"
is_source "$abs" && block "${abs#"$project"/}"
exit 0
