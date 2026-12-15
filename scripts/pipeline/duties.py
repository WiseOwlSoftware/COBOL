#!/usr/bin/env python3
"""duties.py — THE DUTY REGISTRY: every duty of the pipeline with exactly one owner (DESIGN-pipeline.md 5.3, section 6).

    python scripts/pipeline/duties.py check      # the registry's rules over the real tree; exit 1 on any finding
    python scripts/pipeline/duties.py overdue    # the overdue report the health line prints

THE DATA. `duties.json` beside this file is section 6's table in data, one object per duty: its `id`, the `duty`, its
`kind` (one of `KINDS`) and the owner fields of that kind alone:

    step      `step`: an identifier of `STEPS`                          the step of the pipeline process that performs it
    person    `person` and `via`: each a verb of `VERBS` or a tool      a person performs it through a pipeline verb or a
              `<path>#<function>`                                       named tool
    outside   `system`, `document`, `section`                           a component outside the pipeline, with its own
                                                                        check, named in that document's section
    retired   `reason`                                                  no one performs it, and why

and, for every kind but retired, its `trigger`, its `effect` (what performing it leaves true), its `deadline` and the
`overdue` check that reports it late. A retired duty has no trigger, effect, deadline or check.

THE RULES (`findings`; a duty that breaks one cannot be declared):
  - every duty has exactly one owner: the fields of one kind, all of them, and none of another kind's;
  - no two duties name one effect (an effect with two owners is a duty with two owners);
  - every step of `STEPS` is named by a duty, and a step owner is a step of `STEPS`;
  - every id of `duties-before.json`, the inventory the registry replaced, is a duty here (mapped or retired);
  - a person's `via` is a verb of `VERBS` or a function a tracked file defines (`code_findings`);
  - a step whose `code` is set names, in that file, every duty it owns (`code_findings`);
  - an outside owner's document has the section it names, and section 6 of the design agrees with the data on every
    id, kind and step (`document_findings`, run by `check` over the real tree).

THE STEPS. `STEPS` is the one list of the steps the design names (sections 5.1 to 5.11), each with its design section and
the build step of section 8 that builds it. A step's `code` stays unset until its build step points it at the module that
performs it; from then on `code_findings` holds that module to the duties the step owns.

THE OVERDUE REPORT (`overdue_report`). The health line hands it the late items its checks found and the ids of the duties
whose check it ran; the report prints each late item with its owner, and every step or person duty whose check did not run
as NOT CHECKED, so a duty nobody observes is printed, never read as on time. Outside duties are checked by their own
component; retired duties have no check.
"""
from __future__ import annotations

import argparse
import ast
import json
import re
import sys
from collections.abc import Collection, Iterable, Mapping, Sequence
from dataclasses import dataclass
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.append(str(REPO / "scripts"))
from standard_streams import ensure_utf8  # noqa: E402

REGISTRY = HERE / "duties.json"
BEFORE = HERE / "duties-before.json"
DESIGN = "docs/rearchitecture/DESIGN-pipeline.md"
VERDICT = "=== DUTIES: "

KINDS = ("step", "person", "outside", "retired")
#: The owner fields of each kind; a duty carries exactly one kind's.
OWNER_FIELDS: Mapping[str, tuple[str, ...]] = {
    "step": ("step",),
    "person": ("person", "via"),
    "outside": ("system", "document", "section"),
    "retired": ("reason",),
}
NAMING_FIELDS = ("id", "duty", "kind")
#: What every duty a live owner performs states beside its owner.
LIVE_FIELDS = ("trigger", "effect", "deadline", "overdue")


@dataclass(frozen=True)
class Step:
    """A step of the pipeline process: the design section that defines it, the build step of section 8 that builds it,
    and, once built, the repository path of the module that performs it."""
    section: str
    build: int
    code: str | None = None


#: ⛔ THE STEPS THE DESIGN NAMES, one entry per step; a step owner of `duties.json` names one of these.
STEPS: Mapping[str, Step] = {
    "submit": Step("5.1", 8),
    "validate": Step("5.1, 5.2", 8),
    "review": Step("5.1", 8),
    "integrate": Step("5.1", 8),
    "land": Step("5.1", 8),
    "after-landing": Step("5.1", 8),
    "survey": Step("5.1", 8),
    "finisher": Step("5.1", 8),
    "verbs": Step("5.1", 8),
    "nightly-read": Step("5.2", 6),
    "lease": Step("5.5", 5, "scripts/pipeline/worktree_lease.py"),
    "job": Step("5.8", 7, "scripts/pipeline/job_step.py"),
    "owner": Step("5.9", 7, "scripts/pipeline/owner.py"),
    "quota": Step("5.9", 7, "scripts/pipeline/quota.py"),
    "alert": Step("5.9", 7, "scripts/pipeline/owner.py"),
    "process-lock": Step("5.10", 9),
    "ensure": Step("5.10", 9),
    "stop": Step("5.10", 9),
    "breaker": Step("5.10", 9),
    "journal": Step("5.10", 9),
    "health": Step("5.10", 9),
    "adoption": Step("5.11", 9),
}

#: The `pipeline` verbs the design names (5.1, 5.10, 5.11, section 6, section 9); a person's `via` names one of these or a
#: tool.
VERBS = frozenset({
    "pipeline submit", "pipeline run", "pipeline hold", "pipeline release", "pipeline abandon", "pipeline re-arm",
    "pipeline priority", "pipeline claim", "pipeline ledger publish", "pipeline stop", "pipeline ensure",
    "pipeline import",
})
TOOL = re.compile(r"^(?P<path>[\w./-]+\.py)#(?P<function>\w+)$")


@dataclass(frozen=True)
class Duty:
    """One duty of the registry, as `duties.json` holds it."""
    id: str
    duty: str
    kind: str
    owner: Mapping[str, object]
    trigger: str = ""
    effect: str = ""
    deadline: str = ""
    overdue: str = ""

    def label(self) -> str:
        """The owner as the health line prints it."""
        o = self.owner
        if self.kind == "step":
            return f"step {o['step']}"
        if self.kind == "person":
            return f"{o['person']} via {', '.join(o['via'])}"
        if self.kind == "outside":
            return f"{o['system']} ({o['document']} {o['section']})"
        return "retired"


@dataclass(frozen=True)
class Overdue:
    """A late item one duty's check found: the subject it is late for, since when, and what is missing."""
    duty: str
    subject: str
    since: str
    detail: str


def _text(value: object) -> bool:
    return isinstance(value, str) and value.strip() != ""


def parse(rows: Sequence[Mapping[str, object]]) -> tuple[list[Duty], list[str]]:
    """The duties of `rows` (the JSON list) and a finding for every row that does not declare one owner."""
    duties: list[Duty] = []
    bad: list[str] = []
    for n, row in enumerate(rows):
        rid = row.get("id") if isinstance(row, Mapping) else None
        name = rid if _text(rid) else f"row {n}"
        if not isinstance(row, Mapping):
            bad.append(f"{name}: not an object")
            continue
        kind = row.get("kind")
        if kind not in KINDS:
            bad.append(f"{name}: no owner (kind {kind!r} is none of {', '.join(KINDS)})")
            continue
        others = [k for k, fields in OWNER_FIELDS.items() if k != kind and any(f in row for f in fields)]
        if others:
            bad.append(f"{name}: two owners (fields of kind {kind} and of {', '.join(others)})")
            continue
        required = NAMING_FIELDS + OWNER_FIELDS[kind] + (() if kind == "retired" else LIVE_FIELDS)
        extra = sorted(set(row) - set(required))
        if extra:
            bad.append(f"{name}: fields a {kind} duty does not carry: {', '.join(extra)}")
            continue
        missing = [f for f in OWNER_FIELDS[kind] if not (row.get(f) if f == "via" else _text(row.get(f)))]
        if missing:
            bad.append(f"{name}: no owner (its {kind} owner lacks {', '.join(missing)})")
            continue
        empty = [f for f in NAMING_FIELDS + (() if kind == "retired" else LIVE_FIELDS) if not _text(row.get(f))]
        if empty:
            bad.append(f"{name}: no {', '.join(empty)}")
            continue
        if kind == "person" and not (isinstance(row["via"], list) and all(_text(v) for v in row["via"])):
            bad.append(f"{name}: via is not a list of verbs or tools")
            continue
        owner = {f: (tuple(row[f]) if f == "via" else row[f]) for f in OWNER_FIELDS[kind]}
        duties.append(Duty(id=str(rid), duty=str(row["duty"]), kind=str(kind), owner=owner,
                           **{f: str(row[f]) for f in LIVE_FIELDS if f in row}))
    return duties, bad


def _effect_key(effect: str) -> str:
    return " ".join(effect.lower().split()).rstrip(".")


def findings(duties: Sequence[Duty], before_ids: Iterable[str], steps: Mapping[str, Step] = STEPS,
             verbs: Collection[str] = VERBS) -> list[str]:
    """The registry's rules that need no file (module docstring), one finding per break."""
    bad: list[str] = []
    seen: dict[str, Duty] = {}
    for d in duties:
        if d.id in seen:
            bad.append(f"{d.id}: declared twice")
        seen[d.id] = d
    by_effect: dict[str, list[str]] = {}
    for d in duties:
        if d.kind != "retired":
            by_effect.setdefault(_effect_key(d.effect), []).append(d.id)
    bad += [f"{' and '.join(ids)} name one effect: {effect!r}" for effect, ids in by_effect.items() if len(ids) > 1]
    named = {str(d.owner["step"]) for d in duties if d.kind == "step"}
    bad += [f"{d.id}: step owner {d.owner['step']!r} is no step the design names (STEPS)"
            for d in duties if d.kind == "step" and d.owner["step"] not in steps]
    bad += [f"step {s!r} is named by no duty" for s in steps if s not in named]
    for d in duties:
        if d.kind == "person":
            bad += [f"{d.id}: via {v!r} is neither a pipeline verb (VERBS) nor a tool <path>#<function>"
                    for v in d.owner["via"] if v not in verbs and not TOOL.match(str(v))]
    bad += [f"{b}: an id of duties-before.json the registry neither maps nor retires"
            for b in sorted(set(before_ids)) if b not in seen]
    return bad


def _defines(path: Path, function: str) -> bool:
    tree = ast.parse(path.read_text(encoding="utf-8"))
    return any(isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)) and n.name == function for n in tree.body)


def code_findings(duties: Sequence[Duty], repo: Path = REPO, steps: Mapping[str, Step] = STEPS) -> list[str]:
    """The rules that read the code: a person's tool exists, and a built step's module names every duty it owns."""
    bad: list[str] = []
    for d in duties:
        if d.kind != "person":
            continue
        for v in d.owner["via"]:
            m = TOOL.match(str(v))
            if not m:
                continue
            f = repo / m["path"]
            if not f.is_file():
                bad.append(f"{d.id}: tool {v!r}: {m['path']} does not exist")
            elif not _defines(f, m["function"]):
                bad.append(f"{d.id}: tool {v!r}: {m['path']} defines no top-level {m['function']}")
    for name, step in steps.items():
        if step.code is None:
            continue
        f = repo / step.code
        if not f.is_file():
            bad.append(f"step {name!r}: its code {step.code} does not exist")
            continue
        text = f.read_text(encoding="utf-8")
        bad += [f"step {name!r}: {step.code} does not name {d.id}, a duty it owns"
                for d in duties if d.kind == "step" and d.owner["step"] == name and not re.search(rf"\b{d.id}\b", text)]
    return bad


HEADING = re.compile(r"^#{1,6}\s+(.+?)\s*$", re.MULTILINE)


def has_section(text: str, label: str) -> bool:
    """Whether the Markdown `text` has a heading for `label`. A numbered label is the heading's number: the heading
    begins with it and a space or a period and a space (`9` is `## 9. The wave planner`, never `### 9.1 …`); a named
    label is the heading's whole text (`Start here`, never `Start`)."""
    numbered = label[:1].isdigit()
    return any(h == label or numbered and (h.startswith(label + " ") or h.startswith(label + ". "))
               for h in HEADING.findall(text))


SECTION_SIX = re.compile(r"^## 6\. .*?$(?P<body>.*?)^## ", re.MULTILINE | re.DOTALL)
TABLE_ROW = re.compile(r"^\|\s*(?P<id>[A-Z]\d\d)\s*\|[^|]*\|\s*(?P<kind>\w+)\s*\|\s*(?P<owner>[^|]*)\|\s*$", re.MULTILINE)
STEP_CELL = re.compile(r"^`(?P<step>[\w-]+)`")
COUNTS = re.compile(r"^Counts: (?P<counts>[^.]*)\.", re.MULTILINE)


def counts(duties: Sequence[Duty]) -> str:
    """`43 step, 9 person, …`: the duties by owner kind, in `KINDS` order."""
    return ", ".join(f"{sum(d.kind == k for d in duties)} {k}" for k in KINDS)


def document_findings(duties: Sequence[Duty], repo: Path = REPO, design: str = DESIGN) -> list[str]:
    """The rules that read the documents: each outside owner's section exists, and section 6 of the design agrees with
    the data on every id, kind, step and the counts."""
    bad: list[str] = []
    texts: dict[str, str | None] = {}
    for d in duties:
        if d.kind != "outside":
            continue
        doc = str(d.owner["document"])
        if doc not in texts:
            p = repo / doc
            texts[doc] = p.read_text(encoding="utf-8") if p.is_file() else None
        if texts[doc] is None:
            bad.append(f"{d.id}: its owner's document {doc} does not exist")
        elif not has_section(texts[doc], str(d.owner["section"])):
            bad.append(f"{d.id}: {doc} has no section {d.owner['section']!r}")
    p = repo / design
    m = SECTION_SIX.search(p.read_text(encoding="utf-8")) if p.is_file() else None
    if m is None:
        return bad + [f"{design}: no section 6 table"]
    rows = {r["id"]: r for r in TABLE_ROW.finditer(m["body"])}
    by_id = {d.id: d for d in duties}
    bad += [f"{i}: in {design} section 6 and not in the registry" for i in sorted(set(rows) - set(by_id))]
    bad += [f"{i}: in the registry and not in {design} section 6" for i in sorted(set(by_id) - set(rows))]
    for i in sorted(set(rows) & set(by_id)):
        r, d = rows[i], by_id[i]
        if r["kind"] != d.kind:
            bad.append(f"{i}: {design} section 6 says {r['kind']}, the registry {d.kind}")
        elif d.kind == "step":
            cell = STEP_CELL.match(r["owner"].strip())
            if cell is None or cell["step"] != d.owner["step"]:
                bad.append(f"{i}: {design} section 6 names step {cell['step'] if cell else None!r}, "
                           f"the registry {d.owner['step']!r}")
    c = COUNTS.search(m["body"])
    if c is None or c["counts"] != counts(duties):
        bad.append(f"{design} section 6 counts {c['counts'] if c else None!r}, the registry {counts(duties)!r}")
    return bad


def overdue_report(duties: Sequence[Duty], late: Iterable[Overdue], checked: Collection[str]) -> list[str]:
    """The health line's overdue lines (module docstring): each late item, then each step or person duty whose check
    did not run, in id order. A late item of a duty that is not in the registry, not checked, or not a step or person
    duty is a ValueError: no check reports for a duty it does not own."""
    by_id = {d.id: d for d in duties}
    lines: list[tuple[str, str]] = []
    for o in late:
        d = by_id.get(o.duty)
        if d is None or d.kind not in ("step", "person") or o.duty not in checked:
            raise ValueError(f"a late item of {o.duty!r}, which is no checked step or person duty of the registry")
        lines.append((d.id, f"OVERDUE {d.id} [{d.label()}] {o.subject} since {o.since}: {o.detail}"))
    lines += [(d.id, f"NOT CHECKED {d.id} [{d.label()}]: {d.overdue}")
              for d in duties if d.kind in ("step", "person") and d.id not in checked]
    return [line for _, line in sorted(lines, key=lambda x: x[0])]


def load(path: Path = REGISTRY) -> tuple[list[Duty], list[str]]:
    """The registry's duties and the findings `parse` makes of the file."""
    rows = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(rows, list):
        return [], [f"{path.name}: not a JSON list"]
    return parse(rows)


def before_ids(path: Path = BEFORE) -> list[str]:
    """The ids of the inventory the registry replaced."""
    return [str(r["id"]) for r in json.loads(path.read_text(encoding="utf-8"))]


def check(repo: Path = REPO, registry: Path = REGISTRY, before: Path = BEFORE) -> list[str]:
    """Every finding of every rule over the tree at `repo`."""
    duties, bad = load(registry)
    return bad + findings(duties, before_ids(before)) + code_findings(duties, repo) + document_findings(duties, repo)


def main(argv: Sequence[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="The pipeline's duty registry (DESIGN-pipeline.md 5.3).")
    ap.add_argument("command", choices=("check", "overdue"))
    args = ap.parse_args(argv)
    if args.command == "check":
        bad = check()
        for b in bad:
            print(f"RED      {b}")
        duties, _ = load()
        print(f"{VERDICT}{'RED' if bad else 'GREEN'} — {len(duties)} duties: {counts(duties)}"
              + (f"; {len(bad)} finding(s)" if bad else "") + " ===")
        return 1 if bad else 0
    duties, bad = load()
    if bad:
        print("\n".join(f"RED      {b}" for b in bad))
        return 1
    lines = overdue_report(duties, (), ())
    print("\n".join(lines))
    late = sum(x.startswith("OVERDUE") for x in lines)
    print(f"=== DUTIES OVERDUE: {late} overdue, {len(lines) - late} not checked ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
