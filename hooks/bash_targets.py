#!/usr/bin/env python3
"""Print the files a Bash command would write, for KMPCrew's write guard.

Reads the PreToolUse hook payload on stdin and prints one absolute, normalised path per line.
A line starting with "?" names a writer whose targets cannot be known statically (git apply,
patch); the guard treats it as a write to source.

This is a heuristic backstop, not a shell parser. It recognises the ways an agent edits files
from the shell by accident: redirections, tee, in-place sed/perl, cp/mv/install/ln destinations,
rm/truncate/touch, dd of=, git restore / checkout -- / rm / mv. It tracks `cd` between commands.
Anything it cannot parse is allowed.
"""

import json
import os
import re
import shlex
import sys

SEPARATORS = {";", "&&", "||", "|", "|&", "&", "(", ")", "\n"}
REDIRECTS = {">", ">>", ">|", "&>", "&>>"}
WRAPPERS = {"sudo", "env", "command", "nohup", "time", "exec", "builtin"}
HEREDOC = re.compile(r"<<-?\s*(['\"]?)([A-Za-z_][A-Za-z0-9_]*)\1")


def strip_heredocs(cmd):
    """Remove heredoc bodies so their text is not read as commands."""
    out, lines, i = [], cmd.split("\n"), 0
    while i < len(lines):
        line = lines[i]
        out.append(line)
        delims = [m.group(2) for m in HEREDOC.finditer(line)]
        i += 1
        for delim in delims:
            while i < len(lines) and lines[i].strip() != delim:
                i += 1
            i += 1  # skip the delimiter line
    return "\n".join(out)


def tokenize(cmd):
    lex = shlex.shlex(cmd, posix=True, punctuation_chars=True)
    lex.whitespace_split = True
    lex.commenters = ""
    return list(lex)


def is_option(tok):
    return tok.startswith("-") and tok != "-"


def plain(words):
    return [w for w in words if not is_option(w)]


def targets_of(cmd, words):
    """Write targets for one simple command (words exclude redirections)."""
    name = os.path.basename(cmd)
    args = words
    if name in ("tee",):
        return plain(args)
    if name in ("rm", "unlink", "touch", "shred"):
        return [a for a in plain(args)]
    if name == "truncate":
        out, skip = [], False
        for a in args:
            if skip:
                skip = False
                continue
            if a in ("-s", "--size", "-r", "--reference"):
                skip = True
                continue
            if not is_option(a):
                out.append(a)
        return out
    if name in ("cp", "mv", "install", "ln", "rsync"):
        for i, a in enumerate(args):
            if a in ("-t", "--target-directory") and i + 1 < len(args):
                return [args[i + 1]]
            if a.startswith("--target-directory="):
                return [a.split("=", 1)[1]]
        rest = plain(args)
        return rest[-1:] if len(rest) >= 2 else []
    if name in ("sed", "gsed"):
        inplace, scripted, files, skip_next = False, False, [], False
        it = iter(range(len(args)))
        for i in it:
            a = args[i]
            if skip_next:
                skip_next = False
                continue
            if a in ("-e", "--expression", "-f", "--file"):
                scripted = True
                skip_next = True
                continue
            if a == "-i" or a.startswith("--in-place") or re.fullmatch(r"-[A-Za-z]*i[A-Za-z]*", a) or (a.startswith("-i") and len(a) > 2):
                inplace = True
                # BSD sed: `-i ''` or `-i .bak` takes the suffix as the next word
                if a == "-i" and i + 1 < len(args) and (args[i + 1] == "" or args[i + 1].startswith(".")):
                    skip_next = True
                continue
            if is_option(a):
                continue
            files.append(a)
        if not inplace:
            return []
        if not scripted and files:
            files = files[1:]  # the first plain word is the script
        return files
    if name == "perl":
        inplace, scripted, files, skip_next = False, False, [], False
        for a in args:
            if skip_next:
                skip_next = False
                continue
            if re.fullmatch(r"-[A-Za-z]*i.*", a) and not a.startswith("--"):
                inplace = True
                if "e" in a.split("i")[0] or a.endswith("e"):
                    scripted = True
                    skip_next = True
                continue
            if a in ("-e", "-E"):
                scripted = True
                skip_next = True
                continue
            if is_option(a):
                continue
            files.append(a)
        if not inplace:
            return []
        if not scripted and files:
            files = files[1:]
        return files
    if name == "dd":
        return [a[3:] for a in args if a.startswith("of=")]
    if name == "patch":
        return ["?patch (cannot tell which files it changes)"]
    if name == "git":
        rest = list(args)
        while rest and is_option(rest[0]):
            opt = rest.pop(0)
            if opt in ("-C", "-c", "--git-dir", "--work-tree") and rest:
                rest.pop(0)
        if not rest:
            return []
        sub, rest = rest[0], rest[1:]
        if sub in ("apply", "am"):
            return ["?git " + sub + " (cannot tell which files it changes)"]
        if sub == "restore":
            return [a for a in plain(rest)] if "--" not in rest else plain(rest[rest.index("--") + 1:])
        if sub == "checkout" and "--" in rest:
            return plain(rest[rest.index("--") + 1:])
        if sub == "rm":
            return plain(rest)
        if sub == "mv":
            p = plain(rest)
            return p[-1:] if len(p) >= 2 else []
        return []
    return []


def main():
    data = json.load(sys.stdin)
    cmd = data.get("tool_input", {}).get("command", "")
    cwd = data.get("cwd") or os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()
    if not cmd:
        return
    # Line continuations join lines; every other newline ends a command, like `;`.
    cmd = strip_heredocs(cmd).replace("\\\n", " ").replace("\n", " ; ")
    try:
        toks = tokenize(cmd)
    except ValueError:
        return  # unbalanced quotes: allow, like any unparseable command

    found = []
    segment = []

    def flush(seg):
        nonlocal cwd
        words, i = [], 0
        while i < len(seg):
            t = seg[i]
            if t in REDIRECTS or t == ">&":
                if i + 1 < len(seg):
                    target = seg[i + 1]
                    if t != ">&" and not target.isdigit() and target != "-" and target != "/dev/null":
                        found.append((cwd, target))
                i += 2
                continue
            if t in ("<", "<<", "<<<", "<&"):
                i += 2
                continue
            words.append(t)
            i += 1
        while words and (re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*=.*", words[0]) or words[0] in WRAPPERS):
            words.pop(0)
        if not words:
            return
        cmd0, args = words[0], words[1:]
        if cmd0 == "cd" and len(args) == 1 and "$" not in args[0]:
            cwd = resolve(cwd, args[0])
            return
        for t in targets_of(cmd0, args):
            found.append((cwd, t))

    for t in toks:
        if t in SEPARATORS:
            flush(segment)
            segment = []
        else:
            segment.append(t)
    flush(segment)

    seen = set()
    for base, t in found:
        if t.startswith("?"):
            line = t
        elif "$" in t or "`" in t or not t:
            continue  # variables cannot be resolved statically
        else:
            line = resolve(base, t)
        if line not in seen:
            seen.add(line)
            print(line)


def resolve(base, path):
    path = os.path.expanduser(path)
    if not os.path.isabs(path):
        path = os.path.join(base, path)
    return os.path.normpath(path)


if __name__ == "__main__":
    try:
        main()
    except Exception:
        sys.exit(0)
