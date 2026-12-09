#!/usr/bin/env python3
"""comment_history.py - code comments carry no change history (kb/Work PB6973, the owner's rule).

A comment or docstring says what the code does now and why: the spec clause, the rule it enforces (with at most a pointer
to the decision or adjudication note that sets it) and the failure it guards against, in the present tense. History (dates,
wave and run numbers, review round ids, "used to", and ids of defect or analysis notes) belongs in DEVLOG/ and kb/Work.

    python scripts/comment_history.py scan [PATH ...]        every violation, file:line: what (exit 1 when any)
    python scripts/comment_history.py count [PATH ...]       violations per file, worst first
    python scripts/comment_history.py same REF [PATH ...]    each changed file differs from REF in comments only (exit 1 if not)
    python scripts/comment_history.py strip [PATH ...]       remove parenthetical id lists from comments, comment-only

PATHs default to scripts/, src/ and tests/. Files: .py, .cs, .ps1, .psm1, .js, .sh."""
from __future__ import annotations

import ast
import functools
import io
import pathlib
import re
import subprocess
import sys
import tokenize

REPO = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO / "scripts"))
import csharp_lexer  # noqa: E402

SUFFIXES = {".py", ".cs", ".ps1", ".psm1", ".js", ".sh"}
DEFAULT_ROOTS = ("scripts", "src", "tests")
RULE_KINDS = {"decision", "adjudication"}

PATTERNS = (
    ("date", re.compile(r"\b20\d\d-[01]\d-[0-3]\d\b")),
    ("wave/run number", re.compile(r"\b(?:wave|run|train|gate run)s? \d{6,}", re.I)),
    ("review round id", re.compile(r"\b(?:review )?R\d+-\d+\b")),
    ("past tense of the code", re.compile(r"\b(?:used to|no longer|until PB\d+|before PB\d+|since PB\d+)\b", re.I)),
)
NOTE_ID = re.compile(r"\bPB(\d{2,5})\b")


@functools.cache
def note_kind(note: str) -> str:
    """`kind:` of kb/Work/<note>.md, or "missing"."""
    p = REPO / "kb" / "Work" / f"{note}.md"
    if not p.is_file():
        return "missing"
    m = re.search(r"^kind:\s*(\S+)", p.read_text(encoding="utf-8", errors="replace"), re.M)
    return m.group(1) if m else "missing"


def comment_lines(path: pathlib.Path, text: str) -> list[tuple[int, str]]:
    """(line number, text) of every comment and docstring line of the file."""
    out: list[tuple[int, str]] = []
    if path.suffix == ".py":
        try:
            for tok in tokenize.generate_tokens(io.StringIO(text).readline):
                if tok.type == tokenize.COMMENT:
                    out.append((tok.start[0], tok.string))
            tree = ast.parse(text)
        except (SyntaxError, tokenize.TokenError):
            return out
        for node in ast.walk(tree):
            if isinstance(node, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)) and node.body:
                first = node.body[0]
                if isinstance(first, ast.Expr) and isinstance(first.value, ast.Constant) and isinstance(first.value.value, str):
                    for k, line in enumerate(first.value.value.splitlines()):
                        out.append((first.lineno + k, line))
        return out
    if path.suffix == ".cs":
        kinds = csharp_lexer.lex(text).kinds
        lines = text.split("\n")
        pos = 0
        for n, line in enumerate(lines, 1):
            span = kinds[pos:pos + len(line)]
            if csharp_lexer.COMMENT in span:
                out.append((n, "".join(ch for ch, k in zip(line, span) if k == csharp_lexer.COMMENT)))
            pos += len(line) + 1
        return out
    in_block = False
    for n, line in enumerate(text.split("\n"), 1):
        s = line.strip()
        if path.suffix in (".ps1", ".psm1"):
            if "<#" in s:
                in_block = True
            if in_block or s.startswith("#"):
                out.append((n, s))
            if "#>" in s:
                in_block = False
        elif path.suffix == ".js":
            if s.startswith("//") or s.startswith("/*") or s.startswith("*"):
                out.append((n, s))
        elif s.startswith("#"):
            out.append((n, s))
    return out


def violations(path: pathlib.Path) -> list[tuple[int, str, str]]:
    """(line, what, the matched text) of every history mark in the file's comments."""
    try:
        text = path.read_text(encoding="utf-8")
    except (UnicodeDecodeError, OSError):
        return []
    found = []
    for n, line in comment_lines(path, text):
        for what, rx in PATTERNS:
            if m := rx.search(line):
                found.append((n, what, m.group(0)))
        for m in NOTE_ID.finditer(line):
            kind = note_kind(f"PB{m.group(1)}")
            if kind not in RULE_KINDS:
                found.append((n, f"id of a {kind} note", m.group(0)))
    return found


def files(paths: list[str]) -> list[pathlib.Path]:
    roots = [REPO / p for p in (paths or DEFAULT_ROOTS)]
    out = []
    for r in roots:
        cands = [r] if r.is_file() else r.rglob("*")
        out += [p for p in cands if p.is_file() and p.suffix in SUFFIXES
                and not any(part in ("bin", "obj", "node_modules", "__pycache__") for part in p.parts)]
    return sorted(set(out))


def code_only(path: pathlib.Path, text: str) -> str:
    """The file with its comments and docstrings removed and whitespace collapsed: what must not change."""
    if path.suffix == ".py":
        tree = ast.parse(text)
        for node in ast.walk(tree):
            if isinstance(node, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)) and node.body:
                first = node.body[0]
                if isinstance(first, ast.Expr) and isinstance(first.value, ast.Constant) and isinstance(first.value.value, str):
                    node.body = node.body[1:] or [ast.Pass()]
        return ast.dump(tree, include_attributes=False)
    if path.suffix == ".cs":
        kinds = csharp_lexer.lex(text).kinds
        kept = "".join(" " if k == csharp_lexer.COMMENT else ch for ch, k in zip(text, kinds))
        return " ".join(kept.split())
    marks = {lineno for lineno, _ in comment_lines(path, text)}
    return " ".join(" ".join(l for n, l in enumerate(text.split("\n"), 1) if n not in marks).split())


def same(ref: str, paths: list[str]) -> int:
    changed = subprocess.run(["git", "diff", "--name-only", ref, "--", *(paths or DEFAULT_ROOTS)], cwd=REPO,
                             capture_output=True, text=True, check=True).stdout.split()
    bad = 0
    for name in changed:
        p = REPO / name
        if p.suffix not in SUFFIXES:
            continue
        if not p.exists():
            print(f"DELETED {name}: a comment sweep deletes no file"); bad += 1; continue
        old = subprocess.run(["git", "show", f"{ref}:{name}"], cwd=REPO, capture_output=True, text=True, encoding="utf-8")
        if old.returncode != 0:
            print(f"ADDED {name}: a comment sweep adds no file"); bad += 1; continue
        try:
            if code_only(p, old.stdout) != code_only(p, p.read_text(encoding="utf-8")):
                print(f"CODE CHANGED {name}"); bad += 1
        except SyntaxError as e:
            print(f"UNPARSABLE {name}: {e}"); bad += 1
    print(f"=== COMMENT-ONLY: {'GREEN' if not bad else 'RED'} — {len(changed)} changed file(s) vs {ref}, {bad} not comment-only ===")
    return 1 if bad else 0


_ITEM = r"(?:kb/Work )?(?:PB\d{2,5}|R\d+-\d+|wave \d+)"
STRANDED = re.compile(r"^(?P<lead>\s*(?:(?:#:?|///?|\*)\s+)?)(?P<p>[.,;:])[ \t]?(?P<rest>.*)$")
POINTER_LIST = re.compile(r" ?\(" + _ITEM + r"(?:(?:, ?| and |; ?)" + _ITEM + r")*\)")


def _pointer_list(m: re.Match[str]) -> str:
    """A parenthetical made only of note ids, review round ids and wave numbers: kept as its first rule note, else gone."""
    rule = next((f"PB{i}" for i in re.findall(r"PB(\d{2,5})", m.group(0)) if note_kind(f"PB{i}") in RULE_KINDS), None)
    return f" (kb/Work {rule})" if rule else ""


def strip(paths: list[str]) -> int:
    """THE MECHANICAL PASS: remove every parenthetical pointer list from comment lines (`_pointer_list`). A file whose
    result is not comment-only (`code_only` differs) is left as it was and named."""
    changed = refused = 0
    for p in files(paths):
        text = p.read_text(encoding="utf-8")
        marks = {n for n, _ in comment_lines(p, text)}
        if not marks:
            continue
        lines = text.split("\n")
        new = [POINTER_LIST.sub(_pointer_list, l) if n in marks else l for n, l in enumerate(lines, 1)]
        for k in range(1, len(new)):   # a list that opened a line strands its sentence's punctuation: join it upward
            if new[k] != lines[k] and k in marks and (m := STRANDED.match(new[k])) and new[k - 1].strip():
                new[k - 1] = new[k - 1].rstrip() + m.group("p")
                rest = m.group("lead") + m.group("rest")
                new[k] = rest if rest.strip(" \t#:/*") else rest.rstrip()
        if new == lines:
            continue
        out = "\n".join(new)
        try:
            ok = code_only(p, text) == code_only(p, out)
        except SyntaxError:
            ok = False
        if not ok:
            print(f"LEFT {p.relative_to(REPO).as_posix()}: the pass would change code")
            refused += 1
            continue
        p.write_text(out, encoding="utf-8", newline="")
        changed += 1
    print(f"=== STRIP: {changed} file(s) changed, {refused} left as they were ===")
    return 0


def main(argv: list[str]) -> int:
    if not argv or argv[0] not in ("scan", "count", "same", "strip"):
        print(__doc__); return 2
    cmd, rest = argv[0], argv[1:]
    if cmd == "same":
        return same(rest[0], rest[1:])
    if cmd == "strip":
        return strip(rest)
    per = {p: v for p in files(rest) if (v := violations(p))}
    if cmd == "count":
        for p, v in sorted(per.items(), key=lambda kv: -len(kv[1])):
            print(f"{len(v):6d}  {p.relative_to(REPO).as_posix()}")
    else:
        for p, v in per.items():
            for n, what, hit in v:
                print(f"{p.relative_to(REPO).as_posix()}:{n}: {what}: {hit}")
    total = sum(len(v) for v in per.values())
    print(f"=== COMMENT HISTORY: {'GREEN' if not total else 'RED'} — {total} mark(s) in {len(per)} file(s) (kb/Work PB6973) ===")
    return 1 if total else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
