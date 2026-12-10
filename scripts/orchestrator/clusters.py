"""THE PLANNABLE POPULATION (kb/Work PB3728; docs/rearchitecture/DESIGN-orchestrator-loop.md section 16.3): the work
notes (Note, note_of, load_notes, the harm weights), the lead notes that exist only on a report's own branch
(branch_lead_notes, kb/Work PB3150, PB3699), the notes an unlanded branch closes (closed_by_branch, add_closed_notes,
kb/Work PB3473), the fix lane's clusters (fix_clusters.py over the notes that wait on nothing: run_fix_clusters,
declare_fix_lane), a campaign's clusters on the sites its notes declare (campaign_clusters, kb/Work PB2120, PB3242) and
the tiers that order them (lift_tiers, kb/Work PB3423), a cluster's claim (cluster_claim, set_claim), and the size of
a group, the notes whose predicted turns one implementer holds (predicted_turns, turn_budget, notes_cap; kb/Work PB4396).

Its readers: the wave planner (plan_wave.py), the branch survey's train order (prune_worktrees.note_rank: harm_weights) and
the landing lane's conflict brief (land_lane._note_line: note_of). In the import DAG of section 16.10
(scripts/script_layering.py) it imports reports and inflight.
"""
from __future__ import annotations

import dataclasses
import importlib.util
import json
import pathlib
import re
import shutil
import subprocess
import sys
from typing import Any, Callable, Iterable, Mapping

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE.parent / "spec"))
import coord  # noqa: E402
import work  # noqa: E402  (cluster_order: the ONE reader of cluster: and blocked_by:)
from work import parse_frontmatter  # noqa: E402  (the ONE frontmatter reader, with its C# parity twin)
from reports import FINISH_STATUSES, Report  # noqa: E402
from inflight import LANDED_CLASSES, Claim, InFlight, changed_files, collision, collision_set, waits  # noqa: E402

REPO = coord.REPO
FIX_CLUSTERS = REPO / "tools" / "claude-skills" / "skills" / "agent-fleet" / "references" / "fix_clusters.py"


@dataclasses.dataclass
class Note:
    id: str
    status: str
    area: str
    title: str
    rows: list[str]
    body: str
    harm: int = 0
    frontier_model: str = ""  # `frontier_model:`, the frontier model its work runs on under the owner's per-dispatch
                              # approval (MANDATORY-PRACTICES P1; the planner holds it, kb/Work PB3941); "" for none
    examined_attempts: int = 0  # the failed attempts its newest written diagnosis answered (examination, kb/Work PB6983)
    retry_model: str = ""       # the model that diagnosis names for the retry; "" leaves the routing's own choice


#: AN EXAMINATION (kb/Work PB6983): a line, at the start of a line, in the note's text or in one of its addenda (plain
#: Markdown, work.read_addenda: an addendum carries no frontmatter), naming how many failed attempts the written diagnosis
#: answered and, optionally, the model the retry runs on. The planner re-admits a note only while its failed attempts are
#: no more than the examined count (plan_wave.examine_wait).
EXAMINED_LINE = re.compile(r"^examined_attempts:[ \t]*(\d+)[ \t]*$", re.M)
RETRY_MODEL_LINE = re.compile(r"^retry_model:[ \t]*(\S+)[ \t]*$", re.M)


def examination(texts: Iterable[str]) -> tuple[int, str]:
    """(the most failed attempts any written diagnosis answered, the retry_model that same text names) over a note's text
    and its addenda, in name order; a later text wins a tie. (0, "") when no diagnosis was written."""
    best, model = 0, ""
    for text in texts:
        if counts := [int(c) for c in EXAMINED_LINE.findall(text)]:
            if max(counts) >= best:
                best = max(counts)
                model = m.group(1) if (m := RETRY_MODEL_LINE.search(text)) else ""
    return best, model


def harm_weights() -> dict[str, int]:
    """Each harm flag's weight, from `.agent-fleet.json` `harm` (`wrong_answer=16,crashes=8,...`, in work.HARM_FLAGS' order, each weight below the one before: work.py's self-test
    holds the file to it): the one reading, used
    by the planner's ranks and by the branch survey's train order (prune_worktrees.py note_rank, kb/Work PB2981)."""
    fleet = json.loads((REPO / ".agent-fleet.json").read_text(encoding="utf-8"))
    return {k: int(v) for k, v in (p.split("=") for p in fleet["harm"].split(","))}


def predicted_turns(n_notes: int, rules: Mapping[str, Any]) -> float:
    """The turns an implementer is predicted to spend on a group of `n_notes` notes: model_rules.json's fit,
    `wave.turns_per_group` + `wave.turns_per_note` x n (turns_by_group_size.py's least-squares line; kb/Work PB4396,
    PB3718)."""
    w = rules["wave"]
    return w["turns_per_group"] + w["turns_per_note"] * n_notes


def turn_budget(rules: Mapping[str, Any]) -> float:
    """The turns one group may be predicted at: `wave.turn_budget_fraction` of the implementer's turn cap, whose one home
    is its agent definition's maxTurns (coord.agent_turn_cap, kb/Work PB3701); the rest is the margin (kb/Work PB4396)."""
    return rules["wave"]["turn_budget_fraction"] * coord.agent_turn_cap("cobol-implementer")


def notes_cap(rules: Mapping[str, Any]) -> int:
    """THE GROUP SIZE (kb/Work PB4396, owner 2026-11-01 "One step per file"): the most notes one implementer holds, the
    largest n whose predicted_turns fit the turn_budget, and never fewer than one (a note is never split). Every reader
    of a group's size asks this: the planner's group formation and overflow (plan_wave.py), the cluster size handed to
    fix_clusters.py (run_fix_clusters) and a campaign's clusters (campaign_clusters)."""
    w = rules["wave"]
    return max(1, int((turn_budget(rules) - w["turns_per_group"]) // w["turns_per_note"]))


def note_of(text: str, stem: str, harm_weights: dict[str, int]) -> Note | None:
    """One note from its file's text (the one frontmatter reader), or None when it has no frontmatter."""
    fm = parse_frontmatter(text)
    if not fm:
        return None
    rows = fm.get("inventory_rows") or []
    return Note(str(fm.get("id") or stem), str(fm.get("status", "")), str(fm.get("area", "")), str(fm.get("title", "")),
                list(rows) if isinstance(rows, list) else [], str(fm.get("_body", "")),
                sum(w for k, w in harm_weights.items() if fm.get(k) is True), str(fm.get("frontier_model") or ""))


def load_notes(work_dir: pathlib.Path, harm_weights: dict[str, int]) -> dict[str, Note]:
    notes = {}
    for p in sorted(work_dir.glob("PB*.md")):
        text = p.read_text(encoding="utf-8", errors="replace")
        if n := note_of(text, p.stem, harm_weights):
            addenda, _ = work.read_addenda(work_dir, p.name)   # a refused addendum is work.py check's to name
            n.examined_attempts, n.retry_model = examination([text, *(t for _, t in addenda)])
            notes[n.id] = n
        elif work.NOTE_FILE.match(p.name):   # a damaged note leaves the plan as silently as it left the register (PB3654)
            raise SystemExit(f"⛔ {p.name}: unreadable as a work note — {work.unreadable_why(text)}: no plan is made on a "
                             f"register missing a note (python scripts/spec/work.py check)")
    return notes


def branch_lead_notes(reports: list[Report], notes: dict[str, Note], harm_weights: dict[str, int],
                      git: Callable[..., Any]) -> dict[str, Note]:
    """The lead notes of FINDINGS and unfinished (SPLIT, NOT STARTED) reports that main does not have, read from each
    report's own branch: an owner task files its note on its own branch (memory: owner-task-branch-needs-a-note), and
    the planner reads main's register, so the review finisher of `license-product-name` (PB3146) was never planned
    (kb/Work PB3150), nor was the finisher of a SPLIT branch that filed its lead the same way (kb/Work PB3699)."""
    out: dict[str, Note] = {}
    for r in reports:
        if (r.lead in notes or r.lead in out or not r.branch
                or not ((r.review and r.review.verdict == "FINDINGS") or r.status in FINISH_STATUSES)):
            continue
        shown = git("show", f"{r.branch}:kb/Work/{r.lead}.md")
        if shown.returncode == 0 and (n := note_of(shown.stdout, r.lead, harm_weights)):
            out[r.lead] = n
    return out


BRANCH_NOTE_FILE = re.compile(r"kb/Work/(PB\d+)\.md")


def closed_by_branch(branch: str, git: Callable[..., Any]) -> list[str]:
    """The notes a branch CLOSES: every `kb/Work/PB*.md` it changed since it left origin/main whose version ON THE BRANCH
    has a terminal status (work.TERMINAL_STATUSES). The register rule is that a fix flips its note's status in the commit
    that lands it, so this is the mechanical record of what the work finished: a group's implementer routinely closes a
    note beyond the ones it was dispatched with (`PB3383 (+ PB925)`), and neither the report's file name nor the dispatch
    ledger names it (kb/Work PB3473, branch review R1-1)."""
    out = []
    for path in sorted(changed_files(git, f"origin/main...{branch}", "--", "kb/Work")):
        if not (m := BRANCH_NOTE_FILE.fullmatch(path)):
            continue
        shown = git("show", f"{branch}:{path}")
        if shown.returncode == 0 and (n := note_of(shown.stdout, m.group(1), {})) and n.status in work.TERMINAL_STATUSES:
            out.append(m.group(1))
    return sorted(out, key=work.id_order)


def add_closed_notes(reports: list[Report], classify: Callable[[str], str], git: Callable[..., Any],
                     is_ancestor: Callable[[str, str], bool]) -> None:
    """Complete the `notes` of every report whose branch is not on main with the notes the branch closes
    (closed_by_branch), so a DONE branch waiting to land holds every note it finished in `awaiting landing`, not only
    its lead and its dispatch group's (answered_notes), and a SPLIT or FINDINGS branch's finisher, which takes that
    branch's work, is planned for them too: left out, each would be planned again as a fresh cluster group that redoes
    the work the finisher cherry-picks (branch review R2-1). With answered_notes, the only readers of "the notes a
    report answers" (kb/Work PB3473).

    A note that a CONTAINED branch closes belongs to that branch, never to the branch that carries it. A same-file
    successor merges its predecessor's head, so the predecessor's terminal flip is in the successor's diff from main
    too. When the note was credited to the successor's report (the newest), that report superseded the predecessor's
    FINDINGS report. The planner then read the note as `awaiting landing` with the successor and never planned the
    predecessor's review finisher, while the survey held the successor for those same findings. Wave 1143 planned
    nothing that way (PB3489 behind fix-pb3504, kb/Work PB3508). The contained branch's own report decides the note,
    as plan()'s carrier rule already says (`branch_carrier`). `is_ancestor` is the local branches' graph's
    (local_branches), never a `merge-base` per pair (kb/Work PB3582)."""
    unlanded = list(dict.fromkeys(r.branch for r in reports if r.branch and classify(r.branch) not in LANDED_CLASSES))
    closed = {b: closed_by_branch(b, git) for b in unlanded}
    for r in reports:
        if r.branch not in closed:
            continue
        carried = {n for c in unlanded if c != r.branch and is_ancestor(c, r.branch) for n in closed[c]}
        r.notes = list(dict.fromkeys([*r.notes, *(n for n in closed[r.branch] if n not in carried)]))


def ready_notes_view(status: str, view: pathlib.Path, work_dir: pathlib.Path | None = None) -> pathlib.Path:
    """The fix lane's population: the notes of `status` that wait on nothing (work.waiting_on, kb/Work PB3389) and that
    the fix lane works (work.fixable: a harm flag set and not `process_only`, whatever the `kind`, kb/Work PB4951),
    copied into the empty directory `view` for fix_clusters.py to read. Both are derived, never stored, so the
    population is the register's own answer, the one `next` lists, and the public script filters nothing itself. A
    ready prerequisite of a harmed note (work.inherited_harm, kb/Work PB4769) is copied with the harm it owes written
    into the copy's frontmatter and `process_only: false`, so it ranks as that note does; the register's own file is
    never edited."""
    work_dir = work_dir or work.WORK
    items = work.load(work_dir)
    by_id = {i.get("id"): i for i in items}
    owed = work.inherited_harm(items)
    works = {i.get("id") for i in work.with_inherited_harm(items) if work.fixable(i)}
    if view.exists():
        shutil.rmtree(view)
    view.mkdir(parents=True)
    for it in items:
        if it.get("status") == status and it.get("id") in works and not work.waiting_on(it, by_id):
            # the note's text as the register reads it, addenda folded in (work.note_text, kb/Work PB5110): fix_clusters.py
            # reads one file per note, so a Sites paragraph that only an addendum carries must be in that file
            text = work.note_text(it["id"], work_dir) or ""
            (view / it["_file"]).write_text(owing(text, owed[it["id"]]) if it.get("id") in owed else text,
                                            encoding="utf-8", newline="\n")
    return view


def owing(text: str, flags: list[str]) -> str:
    """A note's text with `flags` set true and `process_only` false in its frontmatter (a line added where one is
    absent): the planner's view of a prerequisite that owes a harmed note's harm (kb/Work PB4769)."""
    head, sep, body = text.partition("\n---")
    lines = head.split("\n")
    for key, value in [*((f, "true") for f in flags), ("process_only", "false")]:
        hit = [n for n, ln in enumerate(lines) if ln.startswith(f"{key}:")]
        for n in hit:  # every line of a repeated key: the frontmatter reader keeps the last (review R1-2)
            lines[n] = f"{key}: {value}"
        if not hit:
            lines.append(f"{key}: {value}")
    return "\n".join(lines) + sep + body


def fold_unsited(raw: Mapping[str, Any], notes: Mapping[str, Note]) -> dict[str, Any]:
    """fix_clusters.py's output with every UNSITED note made a group of its own (kb/Work PB4566), the rule the campaign
    lane already follows (campaign_clusters: "a note declaring no site file is a group of its own"). fix_clusters
    resolves a site only against .agent-fleet.json's `src` and `ext` and lists the rest under `unsited`; the planner
    read `clusters` alone, so a ready defect sited in a data file (PB3600 on tests/version-matrix/constructs/, PB3957
    on reserved-words.json) was planned by no wave while the ledger counted it as a group. The group's collision set is
    its note's DECLARED set (declare_fix_lane), so its partition is the same as any cluster's. Returns `clusters` only:
    no reader sees an `unsited` list it could drop."""
    singles = []
    for nid in raw.get("unsited", []):
        n = notes.get(nid)
        harm = n.harm if n else 0
        singles.append({"file": "", "harm": harm, "files": [],
                        "notes": [{"id": nid, "area": n.area if n else "", "harm": harm,
                                   "title": n.title[:140] if n else ""}]})
    return {"clusters": [*raw.get("clusters", []), *singles]}


def run_fix_clusters(status: str, out: pathlib.Path, rules: dict[str, Any]) -> dict[str, Any]:
    """The fix lane's groups: fix_clusters.py --json over the fix lane's population (work.fixable, kb/Work PB4951) of the
    notes that wait on nothing (ready_notes_view), at the planner's group size (notes_cap), written to `out`, and returned
    with every unsited note a group of its own (fold_unsited). The ONE call of fix_clusters.py."""
    if not FIX_CLUSTERS.exists():
        raise SystemExit(f"⛔ {FIX_CLUSTERS} is missing: run `git submodule update --init tools/claude-skills`")
    view = ready_notes_view(status, out.with_name(f"{out.stem}-notes"))
    subprocess.run([sys.executable, str(FIX_CLUSTERS), "--notes", str(view), "--max", str(notes_cap(rules)),
                    "--open-status", status, "--json", str(out)], cwd=REPO, check=True, capture_output=True)
    return fold_unsited(json.loads(out.read_text(encoding="utf-8")), load_notes(view, harm_weights()))


def group_area(c: Mapping[str, Any]) -> str:
    """A cluster's AREA (the `area:` of its notes' frontmatter): the one most of its notes name, the first on a tie;
    "" when none names one (such a cluster is related to nothing, pack_by_cost)."""
    areas = [n.get("area", "") for n in c["notes"] if n.get("area")]
    return max(dict.fromkeys(areas), key=areas.count) if areas else ""


def _merged(parts: list[Mapping[str, Any]]) -> dict[str, Any]:
    """One cluster from `parts` (in order): its notes, the highest harm, the first part's primary file, and the union
    of their declared claims (Claim.__or__ keeps a file whole when either side claims it whole)."""
    claim = Claim()
    for c in parts:
        claim = claim | cluster_claim(c)
    out = {**parts[0], "notes": [n for c in parts for n in c["notes"]], "harm": max(c.get("harm", 0) for c in parts)}
    set_claim(out, claim)
    return out


def _split_by_member(union: list[dict[str, Any]], notes_limit: int) -> list[list[dict[str, Any]]]:
    """Split an oversize file-union BY MEMBER (pack_by_cost step 1): its clusters are joined into MEMBER UNITS (clusters
    whose claims meet by inflight.collision, transitively: same member, or a whole-file claim, stay together), and the units
    fill groups first-fit, the largest first, so a group is as full as the cap allows. A unit over the cap is a group of its
    own (a cluster is never split). Groups of one split share the file but, where the members are known, never a member.
    The clusters are all FREE: running work holds none of their notes (without_held), so no bin can park one."""
    n = len(union)
    parent = list(range(n))

    def find(i: int) -> int:
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for i in range(n):
        for j in range(i + 1, n):
            if collision(cluster_claim(union[i]), cluster_claim(union[j])):
                parent[find(i)] = find(j)
    units: dict[int, list[dict[str, Any]]] = {}
    for i, c in enumerate(union):
        units.setdefault(find(i), []).append(c)
    bins: list[list[dict[str, Any]]] = []
    for unit in sorted(units.values(), key=lambda u: -sum(len(c["notes"]) for c in u)):
        size = sum(len(c["notes"]) for c in unit)
        home = next((b for b in bins if sum(len(c["notes"]) for c in b) + size <= notes_limit), None)
        if home is None:
            bins.append(list(unit))
        else:
            home.extend(unit)
    return bins


def pack_by_cost(clusters: list[dict[str, Any]], notes_limit: int, files_limit: int) -> list[dict[str, Any]]:
    """THE FIX LANE'S GROUPING BY COST (kb/Work PB6357 item 2, owner correction 2026-11-28: "whatever best gets the work
    done at lowest cost"; kb/Work/PB6357/2026-11-28-grouping-by-cost.md). The clusters are the planner's units after
    declare_fix_lane (each carries its DECLARED claim, `files` and `members`). Two steps, in the order given:
      1. THE HARD INVARIANT. Clusters whose claims share a FILE are one group, whatever members they edit (transitively:
         A shares with B and B with C is one group). A union of more than `notes_limit` notes is split BY MEMBER, never
         by file: its clusters fill groups in order, each into the group holding a cluster whose members meet its own
         (inflight.collision, so same-member work stays together), else the first group with room; groups of one split
         share a file but never a member, which the planner then holds as its overflow (plan_wave, kb/Work PB4452).
      2. THE PACKING. Groups of one AREA (the `area:` their notes share; never an empty one) merge, in order, while the
         union stays within `notes_limit` notes and `files_limit` files: fewer, larger groups while they stay reviewable,
         because the fixed cost per group (orientation, spec, build, report) dominates the fix.
    It takes only FREE clusters (without_held cut the notes running work holds before any grouping), so no group it
    returns holds a note: a union of free claims holds nothing a free claim does not.
    `notes_limit` is never above what one implementer holds (notes_cap: the turn prediction is the diff estimate), and is
    the measured cap (measured_params.pack_cap). A cluster is never split (its notes ride on one file already)."""
    n = len(clusters)
    parent = list(range(n))

    def find(i: int) -> int:
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    owner: dict[str, int] = {}
    for i, c in enumerate(clusters):
        for f in cluster_claim(c).files:
            parent[find(i)] = find(owner.setdefault(f, i))
    unions: dict[int, list[int]] = {}
    for i in range(n):
        unions.setdefault(find(i), []).append(i)
    groups: list[list[dict[str, Any]]] = []
    for idx in unions.values():
        union = [clusters[i] for i in idx]
        if sum(len(c["notes"]) for c in union) <= notes_limit:
            groups.append(union)
            continue
        groups += _split_by_member(union, notes_limit)

    packed: list[list[dict[str, Any]]] = []
    for g in groups:
        area = group_area(_merged(g))
        host = next((h for h in packed if area
                     and group_area(_merged(h)) == area
                     and sum(len(c["notes"]) for h_ in (h, g) for c in h_) <= notes_limit
                     and len(set().union(*(cluster_claim(c).files for h_ in (h, g) for c in h_))) <= files_limit), None)
        if host is None:
            packed.append(list(g))
        else:
            host.extend(g)
    return [_merged(g) if len(g) > 1 else g[0] for g in packed]


def declared_by_note(clusters: Iterable[Mapping[str, Any]], declared: Callable[[str], Claim],
                     work_dir: pathlib.Path) -> dict[str, Claim]:
    """{note: its DECLARED claim} (declared_sets, the one computation of what a note's text claims) for every note of
    `clusters` whose kb/Work file exists; a note with no file is absent and claims what its primary file gives it."""
    out: dict[str, Claim] = {}
    for c in clusters:
        for n in c["notes"]:
            if (f := work_dir / f"{n['id']}.md").is_file():
                out[n["id"]] = declared(f.read_text(encoding="utf-8", errors="replace"))
    return out


def declare_fix_lane(clusters: list[dict[str, Any]], declared: Callable[[str], Claim], work_dir: pathlib.Path
                     ) -> dict[str, Claim]:
    """Give each fix-lane cluster its collision set (kb/Work PB3242, PB3670): fix_clusters.py's `files` are the sites
    its scored reading of the notes' prose found (every path and Type.Member a note mentions), which rank and group the
    lane's notes; the partition checks the notes' DECLARED sets plus the cluster's primary file instead
    (collision_set), so a note that discusses a file it does not change never holds a group back. Returns each note's
    declared claim (declared_by_note), which without_held reads for the one decision of what waits."""
    by_note = declared_by_note(clusters, declared, work_dir)
    for c in clusters:
        set_claim(c, collision_set(c["file"], [by_note[n["id"]] for n in c["notes"] if n["id"] in by_note]))
    return by_note


def without_held(clusters: list[dict[str, Any]], by_note: Mapping[str, Claim], running: Mapping[str, InFlight]
                 ) -> tuple[list[dict[str, Any]], dict[str, list[tuple[str, str]]]]:
    """THE POPULATION CUT, before any grouping (the owner's rule: a shared FILE never holds work, only a shared MEMBER;
    kb/Work PB4452, PB6517, PB6971): `(clusters of the notes that wait for nothing, {parked note: inflight.waits})`.
    Each note is asked on its OWN claim (collision_set of its primary file and its own declared claim, `by_note`) against
    the running work, so no grouping step downstream can park a note, as none sees one that waits. A cluster that loses
    notes is rebuilt from the notes it keeps (its claim, its harm); one that loses all is dropped."""
    out: list[dict[str, Any]] = []
    parked: dict[str, list[tuple[str, str]]] = {}
    for c in clusters:
        kept = []
        for n in c["notes"]:
            own = collision_set(c["file"], [by_note[n["id"]]] if n["id"] in by_note else [])
            if holders := waits(own, running, n["id"]):
                parked[n["id"]] = holders
            else:
                kept.append(n)
        if len(kept) == len(c["notes"]):
            out.append(c)
        elif kept:
            rest = {**c, "notes": kept, "harm": sum(n["harm"] for n in kept)}
            set_claim(rest, collision_set(c["file"], [by_note[n["id"]] for n in kept if n["id"] in by_note]))
            out.append(rest)
    return out, parked


def cluster_claim(c: Mapping[str, Any]) -> Claim:
    """A cluster's (or a groups-file entry's) claim: its `files` list and its `members` {file: [names]}."""
    return Claim.of(c.get("files", []), c.get("members"))


def set_claim(c: dict[str, Any], claim: Claim) -> None:
    """Write a claim into a cluster as its `files` list and `members` {file: [names]} (JSON: the campaign's clusters
    file)."""
    c["files"], c["members"] = sorted(claim.files), claim.member_lists()


def load_fix_clusters() -> Any:
    """The public submodule's fix_clusters.py as a module: a campaign reuses its site index and clustering (never a
    fork of them) over a wider tree than .agent-fleet.json gives the fix lane."""
    if not FIX_CLUSTERS.exists():
        raise SystemExit(f"⛔ {FIX_CLUSTERS} is missing: run `git submodule update --init tools/claude-skills`")
    spec = importlib.util.spec_from_file_location("fix_clusters", FIX_CLUSTERS)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def campaign_clusters(view: dict[str, Any], notes: dict[str, Note], texts: dict[str, str], rules: dict[str, Any],
                      fc: Any, repo: pathlib.Path, declared: Callable[[str], set[str]], cap: int | None = None
                      ) -> tuple[list[dict], list[dict], dict[str, list[str]], dict[str, str]]:
    """A campaign's plannable notes as fix_clusters-shaped clusters: `(open, half, deps, waiting)`.

    `view` is work.cluster_order(): every open note of the cluster in tier, then blocked_by order, each with its
    effective tier. A note is PLANNABLE when it is ready, or when every note it waits on is plannable (then plan() runs
    it after them, `deps`); every other note is
    `waiting`, with the reason. Plannable notes are clustered on their DECLARED sites (kb/Work PB3242: the files of
    their site blocks, work.note_sites, each at fix_clusters' path weight, through fix_clusters' `cluster`), never on
    what their prose mentions (57 of PB1754's 63 ready notes DISCUSS plan_wave.py and landing_check.py, and the prose
    scan planned zero groups), one topological depth at a time so a cluster never mixes a blocker with what it blocks;
    a note declaring no site file is a group of its own, ordered by its blocked_by chain. A cluster's `files`, the set
    the partition checks, is collision_set: its notes' declared sets (`declared(text)`, declared_sets: the sites plus
    the member index's callers of what each note moves or changes; PB2118 Draft 8, J2), which never steer the
    clustering itself, plus its primary file. The clusters holding one dependent's blockers merge when they share a
    depth and fit the cap, so the dependent can follow one successor chain. `texts` is {note: its file text}. `cap` is
    the group size, notes_cap's unless the campaign's measured pace lowered it (group_sizes.campaign_cap, kb/Work PB4944)."""
    cap = cap or notes_cap(rules)
    plannable: dict[str, dict] = {}
    waiting: dict[str, str] = {}
    for r in view["notes"]:  # topological order: every blocker is decided before what it blocks
        if r["id"] not in notes or r["id"] not in texts:
            waiting[r["id"]] = "not a kb/Work/PB*.md note: the wave planner dispatches PB notes only"
        elif all(w in plannable for w in r["waiting_on"]):
            plannable[r["id"]] = r
        else:
            waiting[r["id"]] = "waiting on " + ", ".join(w for w in r["waiting_on"] if w not in plannable)
    by_status: dict[str, dict[int, list[dict]]] = {"open": {}, "half": {}}
    for nid, r in plannable.items():
        entry = {"id": nid, "area": r["area"], "harm": notes[nid].harm, "title": r["title"][:140], "tier": r["tier"],
                 "sites": {p: 3 for p in work.note_sites(texts[nid], repo=repo).paths if (repo / p).is_file()},
                 "fileset": declared(texts[nid])}
        by_status["half" if r["status"] == "half" else "open"].setdefault(r["depth"], []).append(entry)
    out: dict[str, list[dict]] = {"open": [], "half": []}
    for key, by_depth in by_status.items():
        for d in sorted(by_depth):
            ns = by_depth[d]
            cl = fc.cluster([n for n in ns if n["sites"]], cap)
            cl += [{"file": "", "harm": n["harm"], "files": [], "notes": [n]} for n in ns if not n["sites"]]
            for c in cl:
                set_claim(c, collision_set(c["file"], [n["fileset"] for n in c["notes"]]))
                c["depth"] = d
                c["tier"] = min((n["tier"] for n in c["notes"]), key=work.tier_rank)
                c["notes"] = [{k: n[k] for k in ("id", "area", "harm", "title")} for n in c["notes"]]
            out[key] += cl
    deps = {nid: list(r["waiting_on"]) for nid, r in plannable.items() if r["waiting_on"]}
    # A successor follows ONE chain, so a note whose blockers fell into two clusters of one depth would wait a whole
    # wave. Merge those clusters while they fit the cap: wave 1025 was planned so by hand (PB2108 + PB2109 in one
    # group, PB2110 after it).
    for nid in deps:  # topological order
        holders = [c for c in out["open"] if any(n["id"] in deps[nid] for n in c["notes"])]
        if len(holders) < 2 or len({c["depth"] for c in holders}) > 1 or sum(len(c["notes"]) for c in holders) > cap:
            continue
        head = holders[0]
        for c in holders[1:]:
            head["notes"] += c["notes"]
            head["harm"] += c["harm"]
            set_claim(head, cluster_claim(head) | cluster_claim(c))
            head["file"] = head["file"] or c["file"]
            head["tier"] = min(head["tier"], c["tier"], key=work.tier_rank)
            out["open"].remove(c)
    lift_tiers(out["open"], deps)
    return out["open"], out["half"], deps, waiting


def lift_tiers(clusters: list[dict], deps: dict[str, list[str]]) -> None:
    """Lower each cluster's `tier` to the lowest tier of every cluster that waits on it, in place (kb/Work PB3423).

    plan() ranks the tier first and letters a dependent only after its blockers' groups, so a blocker's cluster must
    never rank after its dependent's. A NOTE's tier already satisfies that (work.cluster_order's effective tier), but a
    cluster takes its LOWEST note's, so it can outrank the cluster holding the blocker of one of its OTHER notes (a
    tier-1 note beside an untiered dependent whose blocker sits in an untiered cluster). `deps` is {note: its in-wave
    blockers}; a pass only ever lowers a tier, so the loop ends."""
    home = {n["id"]: c for c in clusters for n in c["notes"]}
    lowered = True
    while lowered:
        lowered = False
        for nid, blockers in deps.items():
            for b in blockers:
                if nid in home and b in home and work.tier_rank(home[nid]["tier"]) < work.tier_rank(home[b]["tier"]):
                    home[b]["tier"], lowered = home[nid]["tier"], True
