#!/usr/bin/env python3
"""file_census_notes.py — files the architecture census's findings as kb/Work notes (kb/Work PB2119, the Delete program).

    python scripts/arch/file_census_notes.py <findings.json> --ids PB2155-PB2214[,PB2215-PB2274] [--targets T.json]
                                             [--rerender] [--dry-run] [--notes-dir DIR]
    python scripts/arch/file_census_notes.py --r2 <batch dir>/collected.json [--ids PBa-PBb] [--dry-run]
    python scripts/arch/file_census_notes.py --self-test

R2 (kb/Work PB2560; DESIGN-architecture-review §3 R2): `--r2` files each upheld MECHANISM of a COMPLETE review batch
(decided by scripts/arch/r2_collect.py `mechanisms` from the upheld findings; findings of one wave kind on mostly the
same members that say the same thing are one mechanism, whichever finder found them (a shared site or type is not one:
kb/Work PB3259), and a mechanism an earlier batch filed takes the new ids on its existing note by the same test — the
w1034 refuter's C3) as one note of cluster PB1754 — `kind: analysis` for a
restructuring finding, `kind: defect` for a defect the fleet hands the fix lane — with its sites as backticked paths
each followed by its members in code spans (`site_line`: the form `work.py note_sites` reads, so it, `fix_clusters.py`
and the planner resolve them: kb/Work PB4080), its members as the `**Moves or changes:**`
line (the member index computes the wave's callers from it), its census findings as `census_refs:` (never
`census_ids:`, which is the census filer's own key), and its finding id on `r2_ids:` (the idempotence key). Ids come
from `scripts/orchestrator/alloc.py` unless --ids is given. A note naming a path the committed tree lacks is refused.

One note = one mechanism a single Delete / Unify / Move / Extract wave can take. The grouping is fixed by kind:
  dead-artifact       one note per (class, directory)
  unreachable-type /
  unreachable-family  one note per primary src file (families whose members live in the same file merge)
  clone-family        one note per family
  folder-namespace    one note per disagreement
  multi-type-file /
  misnamed-file       one note per (kind, folder): DESIGN-architecture-review §8.2 rules 2 and 3, computed by the census
                      (rule 6, kb/Work PB2351); a split or rename inside one folder keeps every namespace, so the folder
                      is one Move wave. Filed ONLY with --targets, because the design record's `claims` say which
                      files a designed wave already covers (BoundTree.cs's family split, PB2393/PB2394): without them
                      a claimed file would be filed twice, so the run reports them `layout-needs-targets` instead.
  god-class           filed ONLY with --targets, the design record of DESIGN-architecture-review §8.3 (R1, kb/Work
                      PB2118), kept in the repository at docs/rearchitecture/evidence/arch-census/targets/<sha>.json
                      beside the census record it refines; a god-class finding with no record there is refused,
                      never guessed. A record with `steps` is a designed extraction ORDER: the finding's note is
                      step 1 and every later step is its own note (one note = one wave, because plan_wave.py groups
                      notes), blocked_by the step before it. A note claims ONLY its own step: the class note's target,
                      seam and edited files are step 1's (its Sites stay the census finding's, and the finding's whole
                      target list stays behind its census_ids back-link), and it names the later steps by note id
                      only, so no extraction is claimed twice.
                      A record's `removes` (or a step's) names the DESIGN-architecture-review §8.1 tolerated rows that note removes. A step's
                      `moves` names what it moves or changes (`Ns.Type.Member`, or a type): the note renders it as
                      its `**Moves or changes:**` line, from which scripts/arch/member_index.py computes the callers
                      the wave edits (PB2118 Draft 8, J2); a step without it falls back to every type its Sites
                      declare. Every path a step's `files` or a designed record's `sites` names must exist (or be
                      marked `(new)`), or nothing is filed.
The --targets file also carries `designed` records: waves §8 designs that no census finding names (each tolerated
row's removal in DESIGN-architecture-review §8.1's edges file, a grammar regroup, a re-model). Each is one note keyed by its `key`.

Targets file (schema 2):
  {"schema": 2, "census": "<sha>", "source": "...",
   "targets": {"R0-nnnn": {"targets": [...], "seam": "...", "order": "A|B|C|C+B", "order_text": "...",
                           "blocked_by": [...], "note": "...", "removes": [[from, to, uses], ...],
                           "steps": [{"target": "...", "seam": "...", "files": [...], "moves": [...], "blocked_by": [...],
                                      "note": "...", "removes": [...]}, ...]}},
   "designed": [{"key": "T-...", "wave": "extract|move-rename|grammar|re-model|measure", "what": "...", "sites": [...],
                 "removes": [[from, to, uses], ...], "targets": [...], "seam": "...", "order": "...",
                 "order_text": "...", "blocked_by": [...], "note": "...", "model": "...", "claims": [{"file": "...", "kinds": [...]}]}]}
  A blocked_by entry is a note id (PBnnnn, Rnn), a step reference (`R0-nnnn` = step 1, `R0-nnnn#k`, `R0-nnnn#last`)
  or a designed key; references resolve to note ids when the notes are rendered. A designed record's `claims` names
  (file, finding kinds) it already covers (BoundTree.cs's family split claims the DESIGN-architecture-review §8.2 rule 2-3 findings that kb/Work
  PB2351 makes the census report); a finding of a claimed kind on a claimed file is skipped (`claimed-by-design`).

Never filed: test-only-family / test-only-type ("only tests use it" is a judgment, reported as NEEDS-OPUS), and
god-class without --targets. Unknown kinds are reported, never guessed.

Idempotent: a finding whose id already appears in any note's `census_ids:` line, and a step or designed record whose
key appears in any note's `design_keys:` line, is skipped, so the next run files only what is new. --rerender
rewrites every OPEN note the targets file renders (god-class steps and designed records) whose text differs from what
the file renders now, so the notes and the file never disagree (a note is never hand-edited; its record is). Every
number and site in a note comes from the findings file or the targets file; nothing is measured here.
"""
import argparse
import json
import os
import posixpath
import re
import sys
import pathlib
import subprocess
import tempfile
from collections import OrderedDict

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(REPO, "scripts", "spec"))
import work  # noqa: E402 — named_missing_paths: the one rule that a path a note names exists
import work_editions  # noqa: E402 — a filed note declares the editions it blocks (kb/Work PB5995)
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402
NOTES_DIR = os.path.join(REPO, "kb", "Work")
RECORD_DIR = "docs/rearchitecture/evidence/arch-census"

FRONTMATTER = """---
title: "{title}"
id: {nid}
kind: analysis
status: open
severity: MINOR
area: architecture
wrong_answer: false
crashes: false
silent: false
rejects_legal_source: false
under_rejects: false
process_only: true
blocked_by: {blocked_by}
cluster: ["PB2119"]
spec_refs: []
inventory_rows: []
closes_rows: []
closes_rows_reason: "{reason}"
tags: [wiseowl-cobol, work, analysis]
---
"""

REASON = {"extract": "behavior-neutral restructuring (an Extract wave of the PB2119 program; owner R69 §2-§3); "
                      "no inventory row"}
DEFAULT_REASON = "behavior-neutral restructuring (Delete program PB2119, owner R69 §3); no inventory row"
NOT_FILED = {"god-class": "decomposition targets come from R1 (kb/Work PB2118): pass --targets",
             "test-only-family": "NEEDS-OPUS: 'only tests use it' is a judgment",
             "test-only-type": "NEEDS-OPUS: 'only tests use it' is a judgment",
             "claimed-by-design": "a designed record of the --targets file already covers this finding's file",
             "layout-needs-targets": "a the design's §8.2 rule 2-3 finding is filed only against the design record's claims: pass "
                                     "--targets"}
# DESIGN-architecture-review §8.2 rules 2-3 (the census's per-type columns, rule 6; kb/Work PB2351): the finding kinds a
# designed record's `claims` name, and the model each routes to.
LAYOUT_KINDS = {"multi-type-file": "Sonnet (a rewriter-driven move of each type outside the file's family, R69 §4); a "
                                   "type it judges a member of the type beside it (the design's §8.2 rule 2's companion) returns "
                                   "NEEDS-OPUS",
                "misnamed-file": "Sonnet (a rename, census-measured, mechanical)"}
WAVE_OF_KIND = {"dead-artifact": "delete", "unreachable-type": "delete", "unreachable-family": "delete",
                "clone-family": "unify", "folder-namespace": "move-rename", "god-class": "extract",
                **{k: "move-rename" for k in LAYOUT_KINDS}}
PREFIX = {"delete": "Delete:", "unify": "Unify:", "move-rename": "Move/rename:", "extract": "Extract:",
          "grammar": "Grammar:", "re-model": "Re-model:", "measure": "Measure:"}
EXTRACT_MODEL = "Opus (an extract wave: kb/Work R69 §4; `model_rules.json` routes area architecture to Opus)"


def frontmatter(title, nid, blocked_by=(), reason=DEFAULT_REASON):
    return FRONTMATTER.format(title=title, nid=nid,
                              blocked_by=json.dumps(list(blocked_by)), reason=reason)


def fix_text(s):
    """The findings file carries UTF-8 text that was decoded as cp1252 once; undo that when it round-trips."""
    if not isinstance(s, str):
        return s
    try:
        return s.encode("cp1252").decode("utf-8")
    except (UnicodeEncodeError, UnicodeDecodeError):
        return s


def parse_ranges(spec):
    ids = []
    for part in spec.split(","):
        m = re.fullmatch(r"PB(\d+)-PB(\d+)", part.strip())
        if not m:
            raise SystemExit("bad --ids range: " + part)
        ids.extend("PB%d" % n for n in range(int(m.group(1)), int(m.group(2)) + 1))
    return ids


def note_status(text):
    """A note's `status`, as the register reads it: `work.parse_frontmatter`, quotes stripped (kb/Work PB3196: a raw
    `status:` line prefix kept `"open"` quoted, so --rerender skipped a note work.py calls open). None for a file that
    is not a note or states no status."""
    fm = work.parse_frontmatter(text)
    return fm.get("status") if fm else None


def scan_notes(notes_dir):
    """-> ({census id: note id}, {design key: note id}, {note id: status}). The status comes from the register's
    reader (note_status); the census_ids/design_keys lines are this generator's own body lines."""
    census, design, status = {}, {}, {}
    for name in os.listdir(notes_dir):
        if not name.endswith(".md"):
            continue
        nid = name[:-3]
        with open(os.path.join(notes_dir, name), encoding="utf-8") as fh:
            text = fh.read()
        if (st := note_status(text)) is not None:
            status[nid] = st
        for line in text.splitlines():
            if line.startswith("census_ids:"):
                for x in line[len("census_ids:"):].split(","):
                    if x.strip():
                        census.setdefault(x.strip(), nid)
            elif line.startswith("design_keys:"):
                for x in line[len("design_keys:"):].split(","):
                    if x.strip():
                        design.setdefault(x.strip(), nid)
    return census, design, status


def member_file(member):
    m = re.search(r" @ (.+?):(\d+)$", member)
    return m.group(1) if m else None


def short_type(name):
    return name.rsplit(".", 1)[-1] if name else name


def group_findings(findings):
    """-> ordered list of groups: dict(kind, wave, findings, key). Deterministic: ordered by first finding id."""
    groups = OrderedDict()
    for f in findings:
        k = f["kind"]
        if k == "dead-artifact":
            site = f["site"]
            key = ("dead-artifact", f.get("class", ""), os.path.dirname(site.split(":")[0]))
        elif k in ("unreachable-type", "unreachable-family"):
            if k == "unreachable-type":
                files = tuple(sorted(f["site"]["files"]))
            else:
                files = tuple(sorted({member_file(m) for m in f["site"]["members"]} - {None}))
            if len(files) != 1:
                key = ("unreachable-multi", f["id"])
            else:
                key = ("unreachable", files[0])
        elif k in LAYOUT_KINDS:
            key = ("layout", k, posixpath.dirname(f["site"]["files"][0]))
        else:
            key = (k, f["id"])
        groups.setdefault(key, []).append(f)
    return [{"key": k, "findings": v} for k, v in groups.items()]


def site_files(f):
    s = f.get("site")
    if isinstance(s, str):
        return {s.split(":")[0]}
    if isinstance(s, dict):
        return set(s.get("files", [])) | {member_file(m) for m in s.get("members", [])} - {None}
    if isinstance(s, list):
        return {x.split(":")[0].split(" ")[0] for x in s}
    return set()


class Design:
    """The --targets file plus the note ids its references resolve to."""

    def __init__(self, tf, census_ids=None, design_ids=None):
        self.targets = tf.get("targets", {})
        self.designed = tf.get("designed", [])
        self.census_ids = dict(census_ids or {})   # R0 id -> note id (step 1)
        self.design_ids = dict(design_ids or {})   # design key -> note id
        self.claims = {(c["file"], k) for d in self.designed for c in d.get("claims", []) for k in c["kinds"]}

    def step_count(self, rid):
        return max(1, len(self.targets[rid].get("steps", [])))

    def new_keys(self):
        """Every step (k >= 2) and designed key, in filing order: the targets in census order, then `designed`."""
        keys = []
        for rid, t in self.targets.items():
            keys += ["%s#%d" % (rid, k) for k in range(2, len(t.get("steps", [])) + 1)]
        keys += [d["key"] for d in self.designed]
        return keys

    def resolve(self, ref):
        if re.fullmatch(r"(PB|R)\d+", ref):
            return ref
        m = re.fullmatch(r"(R0-\d+)(?:#(\d+|last))?", ref)
        if m:
            rid, k = m.group(1), m.group(2) or "1"
            if rid not in self.targets:
                raise SystemExit("blocked_by names %s, which has no targets record" % ref)
            k = self.step_count(rid) if k == "last" else int(k)
            nid = self.census_ids.get(rid) if k == 1 else self.design_ids.get("%s#%d" % (rid, k))
        else:
            nid = self.design_ids.get(ref)
        if nid is None:
            raise SystemExit("blocked_by names %s, which resolves to no filed or allocated note" % ref)
        return nid

    def resolve_all(self, refs):
        out = []
        for r in refs:
            nid = self.resolve(r)
            if nid not in out:
                out.append(nid)
        return out


def blocked_sentence(ids):
    tail = []
    if "PB2118" in ids:
        tail.append("PB2118: §8, the target this wave executes, approved by the owner 2026-10-07")
    if "R69" in ids:
        tail.append("R69 §1: Cut 3 is the v1.0 cut, a release decision on the public runtime namespaces (PB2349); "
                    "R69 leaves this list at v1.0")
    return ", ".join(ids) + (" (" + "; ".join(tail) + ")" if tail else "")


def contract(wave):
    return ("**The wave's contract:** every caller changes in the same change (CLAUDE.md rule 4: no alias, shim or "
            "forwarder); the drift test that pinned the thing goes with it, or a new boundary gets one; the §4 oracle "
            "(`python scripts/arch/compare_oracle.py`) proves neutrality; a %s that changes behavior is a "
            "`kind: defect` lead for the fix lane, never part of the wave (PB2119)." % (
                "deletion" if wave == "delete" else "change"))


def render(group, nid, record_path, short_sha, design=None):
    fs = group["findings"]
    k = fs[0]["kind"]
    key = group["key"]
    ids = [f["id"] for f in fs]
    wave = WAVE_OF_KIND[k]
    sites, measured, targets = [], [], []
    needs_opus = [f["id"] for f in fs if "design" in fix_text(f.get("scenario", "")).lower()]
    t = None

    if key[0] == "dead-artifact":
        d = key[2] or "(repository root)"
        what = "%d dead %s artifact(s) in %s" % (len(fs), key[1], d)
        for f in fs:
            path = f["site"].split(":")[0]
            sites.append(whole_site(f["site"], path, fix_text(f["scenario"])) if work.CODE_FILE.search(path)
                         else "- `%s` (%s)" % (f["site"], fix_text(f["scenario"])))
    elif key[0] == "unreachable":
        n = sum(f["measure"]["members"] for f in fs)
        types = []
        for f in fs:
            ty = f["site"].get("family") or f["site"].get("type")
            if ty and ty not in types:
                types.append(ty)
        what = "%s — %d unreferenced members of %s" % (key[1], n, ", ".join(short_type(x) for x in types))
        for f in fs:
            fam = f["site"].get("family") or f["site"].get("type")
            if "members" in f["site"]:
                for m in f["site"]["members"]:
                    sites.append("- %s: `%s`" % (fam, m))
            else:
                sites.append("- type %s (%s; %d lines, %d members)" % (fam, ", ".join(f["site"]["files"]),
                                                                     f["measure"]["lines"], f["measure"]["members"]))
    elif k == "unreachable-family":
        f = fs[0]
        what = "%s — %d unreferenced members" % (f["site"]["family"], f["measure"]["members"])
        sites.extend("- `%s`" % m for m in f["site"]["members"])
    elif k == "clone-family":
        f = fs[0]
        names = [re.search(r"\((.+)\)$", s).group(1) for s in f["site"] if re.search(r"\((.+)\)$", s)]
        mm = f["measure"]
        what = "%s — %d copies, %d tokens" % (" and ".join(names), mm["copies"], mm["tokens"])
        sites.extend("- `%s`" % s for s in f["site"])
    elif k == "god-class":
        f = fs[0]
        t = design.targets.get(f["id"]) if design else None
        if t is None:
            raise SystemExit("no --targets record for god-class finding %s (%s): R1 names the targets, never this "
                             "script" % (f["id"], f["site"]["type"]))
        mm = f["measure"]
        what = "%s — %d lines, %d members, %d file(s) into %d target type(s)" % (
            short_type(f["site"]["type"].replace("+", ".")), mm["lines"], mm["members"], len(f["site"]["files"]),
            len(t["targets"]))
        if t.get("steps"):
            what += "; step 1 of %d: %s" % (len(t["steps"]), t["steps"][0]["target"])
        sites.append("- type `%s`" % f["site"]["type"])
        sites.extend(whole_site(x, x, "the god class is split across its target types, so each file of it is rewritten")
                     for x in f["site"]["files"])
    elif key[0] == "layout":
        rule = "multi-type" if k == "multi-type-file" else "misnamed"
        what = "%d %s file(s) in %s (DESIGN-architecture-review §8.2 rule %s)" % (
            len(fs), rule, key[2], "2" if k == "multi-type-file" else "3")
        why = ("each public type outside the file's family moves to its own file" if k == "multi-type-file"
               else "the file is renamed for the type it holds")
        for f in fs:
            sites.extend(whole_site(x, x, why) for x in f["site"]["files"])
    elif k == "folder-namespace":
        f = fs[0]
        dis = f["measure"]["disagreements"]
        left, right = dis[0].split(" != ")
        what = "%s — namespace %s != folder %s" % (f["site"], left, right)
        sites.append("- folder `%s`" % f["site"])
        sites.extend("- disagreement: `%s`" % x for x in dis)
    else:
        raise SystemExit("unhandled kind " + k)

    for f in fs:
        rule = fix_text(f.get("rule", ""))
        mm = json.dumps(f["measure"], sort_keys=True) if "measure" in f else "none recorded"
        measured.append("%s: rule \"%s\"; measure %s" % (f["id"], rule, mm))
        tg = fix_text(f.get("target", ""))
        if tg not in targets:
            targets.append(tg)

    # the model that may take the wave
    claims_design = [f["id"] for f in fs if f["kind"] == "clone-family"]
    if wave == "extract":
        who = EXTRACT_MODEL
    elif k in LAYOUT_KINDS:
        who = LAYOUT_KINDS[k]
    elif needs_opus or claims_design:
        who = ("NEEDS-OPUS: the finding's scenario or target names a design claim (%s); a Sonnet wave may not decide "
               "it" % ", ".join(needs_opus or claims_design))
    else:
        who = "Sonnet (census-measured, mechanical)"

    title = "%s — %s %s (census %s at %s)" % (nid, PREFIX[wave], what, ", ".join(ids), short_sha)
    body = []
    steps = (t or {}).get("steps") or []
    bb = design.resolve_all(t["blocked_by"] + steps[0].get("blocked_by", []) if steps else t["blocked_by"]) if t else []
    body.append(frontmatter(title.replace('"', "'"), nid, bb, REASON.get(wave, DEFAULT_REASON)).rstrip("\n"))
    body.append("")
    body.append("census_ids: " + ", ".join(ids))
    body.append("")
    body.append("**Wave kind:** %s. **Model:** %s." % (wave, who))
    body.append("")
    body.append("**Sites:**")
    body.extend(sites)
    body.append("")
    body.append("**Measured how:** the R0 census record `%s` (exclusion rules and walkMisses live there). %s"
                % (record_path, " | ".join(measured)))
    body.append("")
    body.append(contract(wave))
    body.append("")
    if t:
        if steps:
            chain = [nid] + [design.resolve("%s#%d" % (fs[0]["id"], j)) for j in range(2, len(steps) + 1)]
            body.append("**This note's target (DESIGN-architecture-review §8.3), step 1 of %d:** %s." % (
                len(steps), steps[0]["target"]))
            body.append("")
            if steps[0].get("files"):
                body.append(step_files_line(steps[0]["files"]))
                body.append("")
            body.extend(file_set_lines(steps[0].get("moves")))
            body.append("**It claims only that step** (one note = one wave; `plan_wave.py` groups notes). Steps 2–%d are "
                        "their own notes, each blocked by the one before it, and each claims its own target: %s." % (
                            len(steps), ", ".join("%d %s" % (j + 1, chain[j]) for j in range(1, len(steps)))))
            body.append("")
        else:
            body.append("**Target types (DESIGN-architecture-review §8.3):** " + "; ".join(t["targets"]) + ".")
            body.append("")
        if t.get("removes"):
            body.append(removes_line(t["removes"]))
            body.append("")
        body.append("**Seam:** " + (steps[0].get("seam") or t["seam"] if steps else t["seam"]) + ".")
        body.append("")
        body.append("**Extraction order:** " + t["order_text"] + (" — " + t["note"] if t.get("note") else "") + ".")
        body.append("")
        body.append("**Blocked by:** " + blocked_sentence(bb) + ". The wave proves the §4 contract and adds the drift "
                    "test that keeps its new boundary true.")
        body.append("")
    else:
        body.append("**Target:** " + " | ".join(targets))
        body.append("")
    return "\n".join(body), title


def render_step(rid, k, nid, finding, design, record_path, short_sha):
    """Step k >= 2 of a designed extraction order: its own note, blocked by step k-1."""
    t = design.targets[rid]
    steps = t["steps"]
    s = steps[k - 1]
    ty = finding["site"]["type"]
    files = s.get("files") or finding["site"]["files"]
    prev = design.resolve("%s#%d" % (rid, k - 1)) if k > 2 else design.resolve(rid)
    bb = design.resolve_all([prev] + s.get("blocked_by", []))
    what = "%s step %d of %d — %s" % (short_type(ty.replace("+", ".")), k, len(steps), s["target"])
    title = "%s — Extract: %s (census %s at %s)" % (nid, what, rid, short_sha)
    body = [frontmatter(title.replace('"', "'"), nid, bb, REASON["extract"]).rstrip("\n"), "",
            "design_keys: %s#%d" % (rid, k), "",
            "**Wave kind:** extract (step %d of %d of `%s`, census %s). **Model:** %s." % (k, len(steps), ty, rid,
                                                                                          EXTRACT_MODEL), "",
            "**Sites:**", "- type `%s`" % ty]
    body += [whole_site(x, x, "the step extracts members out of this file; they are the Moves or changes line below")
             for x in files]
    body += ["", "**Measured how:** the R0 census record `%s` (finding %s; its measures are on step 1, %s)."
             % (record_path, rid, design.resolve(rid)), "", contract("extract"), "",
             "**This step's target (DESIGN-architecture-review §8.3):** " + s["target"] + ".", ""]
    body += file_set_lines(s.get("moves"))
    body += ["**Seam:** " + (s.get("seam") or t["seam"]) + ".", ""]
    if s.get("removes"):
        body += [removes_line(s["removes"]), ""]
    body += ["**Extraction order:** step %d of %d; the step before it is %s%s." % (
                 k, len(steps), prev, (" — " + s["note"]) if s.get("note") else ""), "",
             "**Blocked by:** " + blocked_sentence(bb) + ". The wave proves the §4 contract and adds the drift test "
             "that keeps its new boundary true.", ""]
    return "\n".join(body), title


def step_files_line(files):
    """The structured line naming the files ONE STEP edits (work.STEP_FILES_LABEL, which work.note_sites reads as a site
    block, so a step file outside the census finding's Sites is in the note's declared set: kb/Work PB3242 R1-1)."""
    return ("**%s** (the Sites above are the census finding's, the whole class): " % work.STEP_FILES_LABEL
            + ", ".join(whole_span(x, x, "the step extracts members out of this file") for x in files) + ".")


def file_set_lines(moves):
    """The note's computed file set (PB2118 Draft 8, J2): its `Moves or changes` names, when the record gives them,
    and the sentence that says the callers are computed, never listed."""
    out = []
    if moves:
        out += ["**Moves or changes:** " + ", ".join("`%s`" % m for m in moves) + ".", ""]
    out += ["**Its file set is computed, never listed** (DESIGN-architecture-review §8.7): the files this note names, "
            "plus every file `scripts/arch/member_index.py` finds using or emitting what it moves or changes (" +
            ("the names above and every member of their types its target names" if moves
             else "every type its Sites declare") + "), on the index of the current tree; "
            "`plan_wave.py --cluster` admits the wave on that set, an admission estimate the landing never compares "
            "with (git's merge is the authority on a conflict, and the landing check only names an in-flight branch "
            "whose edits meet the landing's: kb/Work PB4452), and `python scripts/arch/member_index.py --note <id>` "
            "prints it.", ""]
    return out


def missing_design_paths(design, root):
    """The paths the targets file names (steps' `files`, designed records' `sites` and `claims`) that do not exist under
    `root`: a claim on a path the tree lacks would match no finding, so the file it means would be filed twice."""
    spans = ["`%s`" % f for t in design.targets.values() for s in t.get("steps") or [] for f in s.get("files") or []]
    spans += [x for d in design.designed for x in d.get("sites") or []]
    spans += ["`%s`" % c["file"] for d in design.designed for c in d.get("claims") or []]
    return work.named_missing_paths(" ".join(spans), pathlib.Path(root))


def removes_line(removes):
    return ("**Removes (DESIGN-architecture-review §8.1, `tolerated`, census uses at the R0 record):** " +
            "; ".join("`%s → %s` %s" % (a, b, u) for a, b, u in removes) +
            ". The row's `removedBy` names this note; the row is deleted when both observers read zero.")


def render_designed(d, nid, design):
    wave = d["wave"]
    bb = design.resolve_all(d["blocked_by"])
    title = "%s — %s %s" % (nid, PREFIX[wave], d["what"])
    body = [frontmatter(title.replace('"', "'"), nid, bb, d.get("reason") or REASON["extract"]).rstrip("\n"), "",
            "design_keys: " + d["key"], "",
            "**Wave kind:** %s. **Model:** %s." % (wave, d.get("model") or EXTRACT_MODEL), "",
            "**Sites:**"]
    body += ["- " + x for x in d["sites"]]
    body.append("")
    body += file_set_lines(d.get("moves"))
    if d.get("removes"):
        body.append(removes_line(d["removes"]))
        body.append("")
    body += [contract(wave), "",
             "**Target (DESIGN-architecture-review §8):** " + "; ".join(d["targets"]) + ".", "",
             "**Seam:** " + d["seam"] + ".", "",
             "**Extraction order:** " + d["order_text"] + ((" — " + d["note"]) if d.get("note") else "") + ".", "",
             "**Blocked by:** " + blocked_sentence(bb) + ".", ""]
    return "\n".join(body), title


def file_notes(findings_path, id_pool, notes_dir, dry_run, targets=None, rerender=False, path_root=REPO):
    """-> (written, skipped, unused ids, rewritten). `targets` is the --targets file's parsed JSON (or None);
    `path_root` is where the targets file's paths must exist (the repository)."""
    with open(findings_path, encoding="utf-8") as fh:
        findings = json.load(fh)["findings"]
    base = os.path.basename(findings_path)
    sha = base.split(".")[0]
    record_path = "%s/%s.json" % (RECORD_DIR, sha)
    census, dkeys, status = scan_notes(notes_dir)
    design = Design(targets, census, dkeys) if targets is not None else None
    if design and (missing := missing_design_paths(design, path_root)):
        raise SystemExit("the targets file names paths that do not exist: " + ", ".join(missing))
    by_id = {f["id"]: f for f in findings}
    skipped, todo = {}, []
    for f in findings:
        if f["kind"] in NOT_FILED and not (f["kind"] == "god-class" and targets is not None):
            skipped.setdefault(f["kind"], []).append(f["id"])
        elif f["kind"] not in WAVE_OF_KIND:
            skipped.setdefault("UNKNOWN:" + f["kind"], []).append(f["id"])
        elif f["id"] in census:
            skipped.setdefault("already-filed", []).append(f["id"])
        elif f["kind"] in LAYOUT_KINDS and design is None:
            skipped.setdefault("layout-needs-targets", []).append(f["id"])
        elif design and any((p, f["kind"]) in design.claims for p in site_files(f)):
            skipped.setdefault("claimed-by-design", []).append(f["id"])
        else:
            todo.append(f)
    groups = group_findings(todo)
    new_keys = [k for k in design.new_keys() if k not in dkeys] if design else []
    if len(groups) + len(new_keys) > len(id_pool):
        raise SystemExit("need %d ids, only %d allocated" % (len(groups) + len(new_keys), len(id_pool)))
    # allocate every id first, so a reference to a note filed later in this run resolves
    gids = id_pool[:len(groups)]
    kids = id_pool[len(groups):len(groups) + len(new_keys)]
    if design:
        for g, nid in zip(groups, gids):
            if g["findings"][0]["kind"] == "god-class":
                design.census_ids[g["findings"][0]["id"]] = nid
        design.design_ids.update(zip(new_keys, kids))
    out = []
    for g, nid in zip(groups, gids):
        out.append((nid, g["findings"][0]["kind"]) + render(g, nid, record_path, sha[:9], design))
    designed = {d["key"]: d for d in design.designed} if design else {}
    for key, nid in zip(new_keys, kids):
        if key in designed:
            out.append((nid, "designed") + render_designed(designed[key], nid, design))
        else:
            rid, k = key.split("#")
            out.append((nid, "god-class-step") + render_step(rid, int(k), nid, by_id[rid], design, record_path,
                                                             sha[:9]))
    written = []
    for nid, kind, text, title in out:
        path = os.path.join(notes_dir, nid + ".md")
        if os.path.exists(path):
            raise SystemExit("refusing to overwrite " + path)
        text = work_editions.seeded(text)
        if not dry_run:
            with open(path, "w", encoding="utf-8", newline="\n") as fh:
                fh.write(text)
        written.append((nid, kind, title))
    rewritten = []
    if rerender and design:
        mine = [(nid, "god") for rid, nid in census.items() if rid in design.targets] + \
               [(nid, key) for key, nid in dkeys.items()]
        for nid, key in mine:
            if status.get(nid) != "open":
                continue
            if key == "god":
                rid = next(r for r, n in census.items() if n == nid)
                text, _ = render({"key": ("god-class", rid), "findings": [by_id[rid]]}, nid, record_path, sha[:9],
                                 design)
            elif key in designed:
                text, _ = render_designed(designed[key], nid, design)
            elif "#" in key and key.split("#")[0] in design.targets:
                rid, k = key.split("#")
                text, _ = render_step(rid, int(k), nid, by_id[rid], design, record_path, sha[:9])
            else:
                continue
            path = os.path.join(notes_dir, nid + ".md")
            with open(path, encoding="utf-8", newline="") as fh:
                have = fh.read().replace("\r\n", "\n")
            # a re-render keeps the value the note declares (a recorded judgment may have narrowed its seed)
            text = work_editions.seeded(text, work.declared_editions(work.parse_frontmatter(have) or {}))
            if have.rstrip("\n") != text.rstrip("\n"):
                if not dry_run:
                    with open(path, "w", encoding="utf-8", newline="\n") as fh:
                        fh.write(text)
                rewritten.append(nid)
    return written, skipped, id_pool[len(groups) + len(new_keys):], sorted(rewritten)


# ── R2: the review fleet's upheld findings (kb/Work PB2560; DESIGN-architecture-review §3 R2; the R2 review's B5) ──
R2_PREFIX = {"extract": "Extract:", "unify": "Unify:", "move-and-rename": "Move/rename:", "data-ize": "Data-ize:",
             "delete": "Delete:", "modernize": "Modernize:", work.FIX_LANE_WAVE: "Defect:"}
R2_MODEL = {"extract": EXTRACT_MODEL, "unify": EXTRACT_MODEL, "data-ize": EXTRACT_MODEL,
            "move-and-rename": "Sonnet (a rewriter-driven wave, R69 §4); a judgment it meets returns NEEDS-OPUS",
            "delete": "Sonnet (a measured deletion, R69 §4); a judgment it meets returns NEEDS-OPUS",
            "modernize": "Sonnet (one analyzer rule with its code fix, DESIGN-architecture-review §5.5; R69 §4)",
            work.FIX_LANE_WAVE: "the fix lane's routing (`model_rules.json`)"}
# Critical stays MAJOR: the register reserves BLOCKER for an adjudicated severe wrong answer (4 notes of 2,137),
# and the fix lane ranks a defect by its harm flags first; the landing adjudication re-ranks it.
R2_SEVERITY = {"Critical": "MAJOR", "Warning": "MINOR"}
R2_HARM = work.FINDING_HARMS   # the register's harm words and the flag each files as: one table, not a copy per writer
R2_FRONTMATTER = """---
title: "{title}"
id: {nid}
kind: {kind}
status: open
severity: {severity}
area: {area}
""" + "".join("%s: {%s}\n" % (flag, flag) for flag in R2_HARM.values()) + """process_only: {process_only}
blocked_by: []
cluster: ["PB1754"]
spec_refs: {spec_refs}
inventory_rows: []
closes_rows: []
closes_rows_reason: "{reason}"
tags: [wiseowl-cobol, work, {kind}, r2]
---
"""


def scan_r2(notes_dir):
    """-> {note id: what an R2 note says of its mechanism} — its `r2_ids:` (the idempotence key), `r2_members:`, the
    wave kind and the sites, read back from the text `render_r2` writes (the self-test round-trips it), and its status.
    One mechanism, one note across batches too (the w1034 refuter's C3)."""
    out = {}
    for name in sorted(os.listdir(notes_dir)):
        if not name.endswith(".md"):
            continue
        with open(os.path.join(notes_dir, name), encoding="utf-8") as fh:
            text = fh.read()
        if "\nr2_ids:" not in text.replace("\r\n", "\n"):
            continue
        note = {"ids": [], "members": [], "sites": [], "wave_kind": None, "rule": "", "target": "",
                "status": note_status(text), "pinned": set()}
        own = re.search(r"\(R2 \S+ at ([0-9a-f]{7,40})\)", text)       # the title's pin: the note's own findings
        also = {m.group(1): m.group(2) for m in re.finditer(
            r"^\*\*Also found as\*\* `([^`]+)` \(pair [^,]+, R2 at ([0-9a-f]{7,40});", text, re.M)}  # merge_into_note's
        for line in text.splitlines():
            if line.startswith("**Rule it breaks:** "):   # the statements that say WHICH mechanism (PB3259)
                note["rule"] = line[len("**Rule it breaks:** "):]
            elif line.startswith("**Target:** "):
                note["target"] = line[len("**Target:** "):]
            elif line.startswith("r2_ids:"):
                note["ids"] = [x.strip() for x in line[len("r2_ids:"):].split(",") if x.strip()]
            elif line.startswith("r2_members:"):
                note["members"] = [x.strip() for x in line[len("r2_members:"):].split(",") if x.strip()]
            elif line.startswith("**Wave kind:** "):
                note["wave_kind"] = line[len("**Wave kind:** "):].split(".")[0].strip()
            elif line.startswith("- `") and "`" in line[3:]:
                note["sites"].append(line[3:line.index("`", 3)])
        # (pin, id): a finding's id is numbered within its shard, so the next pin's review reuses it for another
        # finding (the notes branch's review R1-1: batch 4c's ten ids met cd85e4901 notes and were dropped unfiled)
        note["pinned"] = {(also.get(i, own.group(1) if own else "")[:9], i) for i in note["ids"]}
        out[name[:-3]] = note
    return out


def r2_merge(group):
    """One mechanism's upheld records (the primary first) -> the record its ONE note renders: the primary's prose,
    and every id, file, site, member, census row, harm and checked clause of the group (the w1034 refuter's C3)."""
    m = dict(group[0])

    def union(key):
        seen = []
        for r in group:
            for x in r.get(key) or []:
                if x not in seen:
                    seen.append(x)
        return seen
    for k in ("files", "sites", "members", "census_ids", "harm", "spec_refs"):
        m[k] = union(k)
    m["severity"] = min((r["severity"] for r in group), key=["Critical", "Warning", "Suggestion"].index)
    m["ids"] = [r["id"] for r in group]
    m["also"] = group[1:]
    return m


WHOLE_FILE_REASON = "the R2 finder named the file without a member"


def whole_site(span: str, path: str, why: str) -> str:
    """One site bullet that claims the file whole: a code file says why (`(whole: why)`, the one form `work.py check`
    accepts for a code file named without members: work.SITES_RULE, kb/Work PB3797); any other file is named bare."""
    return "- " + whole_span(span, path, why)


def whole_span(span: str, path: str, why: str) -> str:
    return "`%s`%s" % (span, " (whole: %s)" % why if work.CODE_FILE.search(path) else "")


def site_line(span: str, path: str, sym: str | None, repo: pathlib.Path | None = None) -> str:
    """One bullet of an R2 note's `**Sites:**` block in the form `work.note_sites` reads (kb/Work PB4080): the path (with
    its `:lines`) in a code span, then a parenthesis that OPENS with the member names each in a code span of its own
    (`work.member_name` is the one definition of a name; the finder's remaining words follow them as prose). A finder's
    symbol that names no member, and a code file named with no symbol, claim the file whole with the reason the register
    requires (`(whole: why)`, work.SITES_RULE) instead of a prose parenthesis the reader would take for the same. With
    `repo` (the tree the note is filed on) a name the file does not declare there (a finder's misspelt or misplaced
    member, which `work.py check` refuses as a claim of no unit) is kept as prose, so the file is claimed whole."""
    pieces = [p.strip().strip("`") for p in (sym or "").split(",") if p.strip()]
    names = [n for n in map(work.member_name, pieces) if n]
    prose = [p for p in pieces if not work.member_name(p)]
    if repo is not None and names:
        gone = set(work.undeclared_names(repo / path, tuple(names)))
        prose += ["%s is declared by no unit of the file" % n for n in names if n in gone]
        names = [n for n in names if n not in gone]
    if names:
        tail = " (%s%s)" % (", ".join("`%s`" % n for n in names), "; " + ", ".join(prose) if prose else "")
    elif prose:
        tail = " (whole: %s)" % ", ".join(prose)
    else:
        return whole_site(span, path, WHOLE_FILE_REASON)
    return "- `%s`%s" % (span, tail)


#: The design document an R2 finding's bare `§N` names (DESIGN-architecture-review §3 R2: a finder cites the target
#: architecture's sections, `§8.3`, not the standard's clauses, which r2_collect carries as `spec_refs`).
R2_DESIGN_DOC = "DESIGN-architecture-review"
_BARE_SECTION = re.compile(r"(?<![\w:./-])§(\d+(?:\.\d+)*+)(?![\w:]|\.\w)")
#: What may stand just left of a bare `§N` this filer qualifies: nothing, punctuation, or a plain lower-case word
#: ("row of §8.3"). A document's name there (`R69 §4`, `PROMPT.md §4`, `DESIGN-architecture-review §8.3`) owns the  # citation-audit: example
#: number, and the number is left as written (the notes branch's review R1-2).
_PLAIN_LEFT = re.compile(r"(?:(?:^|[\s(\[])[A-Za-z][a-z]*|^|[(\[,;:\"'`—–.*_])\s*$")


def design_doc(root):
    """DESIGN-architecture-review.md in the tree at `root`."""
    return pathlib.Path(root) / "docs" / "rearchitecture" / (R2_DESIGN_DOC + ".md")


def design_sections(root):
    """The section numbers DESIGN-architecture-review.md heads in the tree at `root` (`## 8.`, `### 8.3 ...` ->
    {"8", "8.3"}). The filer reads the repository it files against (`file_r2`'s `path_root`); the self-test plants its
    own document, because it runs as a compiler test (RepoDrift's ArchReviewFleetDriftTests) and no compiler test opens
    a Markdown file (kb/Work PB4453; the inert watch holds it)."""
    path = design_doc(root)
    heads = re.findall(r"^#+\s+(\d+(?:\.\d+)*)\.?\s", path.read_text(encoding="utf-8"), re.M)
    return frozenset(heads)


def qualify_design_refs(text, sections):
    """Name the document of every bare `§N` in an R2 note's text that heads a section of DESIGN-architecture-review
    and has no document named just left of it: `§8.3` -> `DESIGN-architecture-review §8.3` (kb/Work PB6517's notes
    branch: batch 4c's eight notes carried 13 bare `§8.x`, which the CITATIONS audit reads as the standard's clauses).
    A bare number that is no section of that document is left as written, so the audit still judges it."""
    def one(m):
        left = text[max(0, m.start() - 40):m.start()]
        if m.group(1) not in sections or not _PLAIN_LEFT.search(left):
            return m.group(0)
        return R2_DESIGN_DOC + " " + m.group(0)
    return _BARE_SECTION.sub(one, text)


def render_r2(rec, nid, pin, areas, sections, repo=None):
    wave = rec["wave_kind"]
    defect = wave == work.FIX_LANE_WAVE or rec["kind"] == "defect"
    harm = {v: "true" if k in (rec.get("harm") or []) else "false" for k, v in R2_HARM.items()}
    title = "%s — %s %s (R2 %s at %s)" % (nid, R2_PREFIX[wave], rec["title"].rstrip("."), rec["pair"], pin[:9])
    clauses = sorted({str(r["clause"]) for r in rec.get("spec_refs") or []})
    fm = R2_FRONTMATTER.format(
        title=title.replace('"', "'"), nid=nid, kind="defect" if defect else "analysis",
        severity=R2_SEVERITY.get(rec["severity"], "MINOR"),
        area=areas.get(re.sub(r"-[0-9]+$", "", rec["shard"]), "architecture") if defect else "architecture",
        process_only="false" if defect else "true", spec_refs=json.dumps(clauses),
        reason=("open; an R2 review finding for the fix lane (PB1754): the inventory row it touches is decided when it "
                "is fixed") if defect else
               ("behavior-neutral restructuring (an R2 finding of the PB1754 review, DESIGN-architecture-review §3 R2); "
                "no inventory row"), **harm)
    body = [fm.rstrip("\n"), "", "r2_ids: " + ", ".join(rec.get("ids") or [rec["id"]])]
    if rec.get("members"):
        body.append("r2_members: " + ", ".join(rec["members"]))
    if rec.get("census_ids"):
        body.append("census_refs: " + ", ".join(rec["census_ids"]))
    body += ["", "**Wave kind:** %s. **Model:** %s." % (wave, R2_MODEL[wave]), "", "**Sites:**"]
    named = set()
    for s in rec["sites"]:
        m = re.match(r"^(\S+?)(:[\d,-]+)?(?:\s+\((.+)\))?$", s.strip())
        path, lines, sym = (m.group(1), m.group(2) or "", m.group(3)) if m else (s, "", None)
        named.add(path)
        body.append(site_line(path + lines, path, sym, repo))
    body += [site_line(f, f, None) for f in rec["files"] if f not in named]
    body.append("")
    if not defect:
        body += file_set_lines(rec.get("members"))
    body += ["**Rule it breaks:** " + rec["rule"], "", "**Scenario:** " + rec["scenario"], ""]
    measured = "R2 batch finding `%s` (pair %s), read in the pinned tree at %s; skeptics %s." % (
        rec["id"], rec["pair"], pin[:12], ", ".join("%s %s" % (k, v) for k, v in sorted(rec.get("votes", {}).items())))
    if rec.get("measurement"):
        measured += " Measurement: " + rec["measurement"]
    if rec.get("analyzer_rule"):
        measured += " Analyzer rule: `%s`." % rec["analyzer_rule"]
    body += ["**Measured how:** " + measured, ""]
    if clauses:
        # A spec_ref's clause is a clause of the 2023 standard (r2_collect validates it so): the edition form.
        body += ["**Spec:** " + "; ".join(f'§2023:{r["clause"]} "{r["text"]}" (`cite.py --check` passed at collection)'
                                          for r in rec["spec_refs"]), ""]
    if rec.get("corrections_applied"):
        body += ["**Skeptics' corrections applied:** " + " | ".join(
            "%s lens: %s %s -> %s" % (c["lens"], c["field"], json.dumps(c["was"], ensure_ascii=False),
                                      json.dumps(c["now"], ensure_ascii=False)) for c in rec["corrections_applied"]), ""]
    body += ["**Target:** " + rec["target"], "", "**Design reference:** " + rec["design_ref"] + ".", ""]
    if rec.get("owner_question"):
        body += ["**Owner question:** " + rec["owner_question"], ""]
    if rec.get("also"):
        body += ["**Also found as** (the same mechanism, merged before filing; every provenance kept):"]
        body += ["- `%s` (pair %s; skeptics %s): %s" % (
            a["id"], a["pair"], ", ".join("%s %s" % (k, v) for k, v in sorted(a.get("votes", {}).items())),
            a["title"].rstrip(".")) for a in rec["also"]]
        body.append("")
    if not defect:
        body += [contract("delete" if wave == "delete" else "extract"), ""]
    return qualify_design_refs("\n".join(body), sections), qualify_design_refs(title, sections)


def merge_into_note(path, rec, new_ids, pin, dry_run):
    """Add a later batch's finding of an already-filed mechanism to its note: its ids on `r2_ids:` and one
    `Also found as` line per new record, so one mechanism keeps one note and every provenance."""
    with open(path, encoding="utf-8", newline="") as fh:
        text = fh.read().replace("\r\n", "\n")
    lines = text.split("\n")
    for i, line in enumerate(lines):
        if line.startswith("r2_ids:"):
            have = [x.strip() for x in line[len("r2_ids:"):].split(",") if x.strip()]
            lines[i] = "r2_ids: " + ", ".join(have + [x for x in new_ids if x not in have])
            break
    adds = [r for r in [rec] + list(rec.get("also") or []) if r["id"] in new_ids]
    text = "\n".join(lines).rstrip("\n") + "\n\n" + "\n".join(
        "**Also found as** `%s` (pair %s, R2 at %s; skeptics %s): %s" % (
            r["id"], r["pair"], pin[:9], ", ".join("%s %s" % (k, v) for k, v in sorted(r.get("votes", {}).items())),
            r["title"].rstrip(".")) for r in adds) + "\n"
    if not dry_run:
        with open(path, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(text)


def alloc_ids(n):
    """`n` kb/Work ids from the ONE locked allocator (scripts/orchestrator/alloc.py)."""
    if n == 0:
        return []
    out = subprocess.run([sys.executable, os.path.join(REPO, "scripts", "orchestrator", "alloc.py"), "pb", str(n)],
                         capture_output=True, text=True, check=True).stdout.strip().splitlines()[-1]
    m = re.fullmatch(r"PB(\d+)(?:-PB(\d+))?", out.strip())
    if not m:
        raise SystemExit("alloc.py answered %r" % out)
    a, b = int(m.group(1)), int(m.group(2) or m.group(1))
    if b - a + 1 != n:
        raise SystemExit("alloc.py reserved %s for %d notes" % (out, n))
    return ["PB%d" % k for k in range(a, b + 1)]


def file_r2(collected_path, id_pool, notes_dir, dry_run, path_root=REPO, areas=None):
    """-> (written, skipped {reason: [finding ids]}, unused ids). One note per MECHANISM of the batch's upheld
    findings (r2_collect.py's `mechanisms`, the w1034 refuter's C3), carrying every id; a mechanism an earlier batch
    already filed gets its new ids added to that note instead of a second note; a batch that is not COMPLETE is
    refused (an unverified duplicate upheld later would otherwise become a second note); a note naming a path the
    committed tree lacks is refused."""
    with open(collected_path, encoding="utf-8") as fh:
        rep = json.load(fh)
    if not rep.get("complete"):
        raise SystemExit("the batch is not COMPLETE (%s): run `r2_collect.py --out <batch dir> --launch`, launch the "
                         "launch.js it writes, and collect again until it is" % "; ".join(rep.get("relaunch") or ["no verdict: re-run r2_collect.py"]))
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import r2_collect
    if areas is None:
        import r2_subsystems
        areas = {s["key"]: s["area"] for s in r2_subsystems.TABLE}
    notes = scan_r2(notes_dir)
    pin9 = rep["pin"][:9]
    filed = {i: nid for nid, n in notes.items() for (p, i) in n["pinned"] if p == pin9}
    # a note that names no pin (its title carries no `(R2 <pair> at <pin>)`: PB6139-PB6141) may hold this pin's finding:
    # it is read as filed, never filed twice, and named in its own skip reason so a person confirms it is this finding
    unpinned = {i: nid for nid, n in notes.items() for (p, i) in n["pinned"] if not p}
    filed = {**{i: nid for i, nid in unpinned.items() if i not in filed}, **filed}
    skipped = {}
    for b in ("refuted", "unverified", "leads", "invalid", "already_tracked"):
        if rep.get(b):
            skipped["not upheld: " + b] = [r["id"] for r in rep[b]]
    tracked = work.tracked_paths(pathlib.Path(path_root))
    upheld = {r["id"]: r for r in rep.get("upheld", [])}
    todo = []
    for mech in r2_collect.mechanisms(rep.get("upheld", [])):   # decided here, never read back from a collected.json an older rule wrote
        rec = r2_merge([upheld[mech["primary"]]] + [upheld[i] for i in mech["ids"] if i != mech["primary"]])
        new_ids = [i for i in mech["ids"] if i not in filed]
        by_id = next((filed[i] for i in mech["ids"] if i in filed), None)
        by_mechanism = None if by_id else next(
            (nid for nid, n in notes.items() if n["wave_kind"] and r2_collect.same_mechanism(rec, n)), None)
        into = by_id or by_mechanism
        named = set(rec["files"]) | {x.strip().split(" ")[0].split(":")[0] for x in rec["sites"]}
        missing = sorted(p for p in named if p not in tracked and not work.is_build_output(p))
        if not new_ids:
            for i in mech["ids"]:
                if unpinned.get(i) == filed[i]:
                    skipped.setdefault("filed in a note that names no pin (confirm it is this finding)", []).append(
                        "%s -> %s" % (i, filed[i]))
                else:
                    skipped.setdefault("already-filed", []).append(i)
        elif into:
            if notes[into]["status"] in work.TERMINAL_STATUSES:
                # a finding of the same mechanism as a closed note is named with that note, never dropped unseen (PB3259):
                # the landing may predate the pin (a residual the note did not fix) or follow it (stale)
                if by_id:
                    skipped.setdefault("already-filed (its note is %s)" % notes[into]["status"], []).extend(new_ids)
                else:
                    skipped.setdefault("same mechanism as a %s note (confirm its landing fixed this finding, else file it)"
                                       % notes[into]["status"], []).extend("%s -> %s" % (i, into) for i in new_ids)
            else:
                merge_into_note(os.path.join(notes_dir, into + ".md"), rec, new_ids, rep["pin"], dry_run)
                skipped.setdefault("merged into an existing note", []).extend("%s -> %s" % (i, into) for i in new_ids)
        elif missing:   # the pin's path is gone from the committed tree: a stale finding, re-reviewed, never filed
            skipped.setdefault("stale-path", []).append("%s (%s)" % (rec["id"], ", ".join(missing)))
        else:
            todo.append(rec)
    if id_pool is None:   # ids go only to the notes written: a stale or filed finding takes none
        id_pool = ["PB(new%d)" % (i + 1) for i in range(len(todo))] if dry_run else alloc_ids(len(todo))
    if len(todo) > len(id_pool):
        raise SystemExit("need %d ids, only %d allocated" % (len(todo), len(id_pool)))
    written = []
    sections = design_sections(path_root) if todo else frozenset()
    for r, nid in zip(todo, id_pool):
        text, title = render_r2(r, nid, rep["pin"], areas, sections, pathlib.Path(path_root))
        text = work_editions.seeded(text)
        path = os.path.join(notes_dir, nid + ".md")
        if os.path.exists(path):
            raise SystemExit("refusing to overwrite " + path)
        if not dry_run:
            with open(path, "w", encoding="utf-8", newline="\n") as fh:
                fh.write(text)
        written.append((nid, r["wave_kind"], title))
    return written, skipped, id_pool[len(written):]


#: The headings the self-test plants as its DESIGN-architecture-review.md (`plant_design`): a whole-number section with
#: and without its closing dot, dotted children, and a heading with no number.
_PLANTED_DESIGN = "\n\n".join(["# Title", "## 4. Oracles", "## 5 Rules", "### 5.1 Single responsibility", "## 8. Target",
                               "### 8.2 Layout", "### 8.3 Types", "## Appendix"]) + "\n"


def plant_design(root):
    path = design_doc(root)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(_PLANTED_DESIGN, encoding="utf-8", newline="\n")


def self_test_r2():
    with tempfile.TemporaryDirectory() as dtmp:
        plant_design(dtmp)
        secs = design_sections(dtmp)
    assert secs == {"4", "5", "5.1", "8", "8.2", "8.3"}, sorted(secs)
    cases = {  # citation-audit: example
        "row of §8.3; §2023:8.3; §14.9.1": "row of DESIGN-architecture-review §8.3; §2023:8.3; §14.9.1",  # citation-audit: example
        "(§8.3)": "(DESIGN-architecture-review §8.3)",  # citation-audit: example
        "Amend §8.3's row. §8.2 next": "Amend DESIGN-architecture-review §8.3's row. DESIGN-architecture-review §8.2 next",  # citation-audit: example
        "PROMPT §4": "PROMPT §4",  # citation-audit: example
        "**Design reference:** §8.3.": "**Design reference:** DESIGN-architecture-review §8.3.",  # citation-audit: example
        "DESIGN-architecture-review §8.2": "DESIGN-architecture-review §8.2",  # citation-audit: example
        "DESIGN-architecture-review.md §8.3": "DESIGN-architecture-review.md §8.3",  # citation-audit: example
        "kb/Work R69 §4": "kb/Work R69 §4",  # citation-audit: example
        "PROMPT.md §4": "PROMPT.md §4",  # citation-audit: example
        "§8.3.1a and §8.3.": "§8.3.1a and DESIGN-architecture-review §8.3.",  # citation-audit: example
    }
    for src, want in cases.items():
        got = qualify_design_refs(src, secs)
        assert got == want, (src, got, want)

    def rec(i, **kw):
        r = {"id": "s1--architecture--f1#%d" % i, "pair": "s1--architecture", "shard": "s1", "dimension": "architecture",
             "kind": "finding", "title": "split T", "rule": "§5.1 single responsibility", "scenario": "two reasons",  # citation-audit: example
             "target": "T and U", "files": ["src/T.cs"], "sites": ["src/T.cs:10-90 (N.T.F)"], "members": ["N.T.F"],
             "census_ids": ["R0-0001"], "design_ref": "§8.3", "wave_kind": "extract", "severity": "Warning",
             "existing_note": "", "owner_question": "", "votes": {"rule": "upheld", "scenario": "upheld", "site": "refuted"},
             "corrections_applied": []}
        r.update(kw)
        return r

    def mech(*ids):
        return {"primary": ids[0], "ids": sorted(ids), "why": []}
    clause = {"clause": "14.9.8.4", "text": "Otherwise, arithmetic-expression-1 is evaluated to produce an algebraic value"}
    with tempfile.TemporaryDirectory() as tmp:
        os.makedirs(os.path.join(tmp, "src"))
        for f in ("T.cs", "D.cs", "U.cs"):
            with open(os.path.join(tmp, "src", f), "w", newline="\n") as fh:
                if f == "T.cs":   # the member the findings name, so the writer keeps it as a member (not a whole-file claim)
                    fh.write("namespace N\n{\n    public class T\n    {\n        public void F() { }\n    }\n}\n")
        plant_design(tmp)   # file_r2 reads the design's sections from the tree it files against
        stage(tmp)
        nd = os.path.join(tmp, "Work")
        os.mkdir(nd)
        cp = os.path.join(tmp, "collected.json")
        dup = rec(1, id="s1--architecture--f2#1", files=["src/T.cs", "src/U.cs"], sites=["src/T.cs:80-120 (N.T.F)", "src/U.cs:1-9"],
                  title="the same split, seen from the far end", severity="Critical")
        d = rec(2, wave_kind=work.FIX_LANE_WAVE, kind="defect", harm=["wrong-answer"], files=["src/D.cs"],
                sites=["src/D.cs:3"], severity="Critical", spec_refs=[clause], members=[])
        upheld = [rec(1), dup, d, rec(3, files=["src/Gone.cs"], sites=["src/Gone.cs:1"], members=["N.G.H"])]
        batch = {"pin": "abcdef0123456789", "complete": True, "relaunch": [], "upheld": upheld,
                 "mechanisms": [mech(rec(1)["id"], dup["id"]), mech(d["id"]), mech(rec(3)["id"])],
                 "refuted": [rec(9)], "leads": [rec(8)]}
        with open(cp, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(dict(batch, complete=False, relaunch=["1 finding(s) unverified"]), fh)
        try:
            file_r2(cp, ["PB9100"], nd, False, tmp, {"s1": "binding"})
            raise AssertionError("an incomplete batch was filed")
        except SystemExit as e:
            assert "not COMPLETE" in str(e) and "unverified" in str(e), e
        with open(cp, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(batch, fh)
        areas = {"s1": "binding"}
        w, s, tail = file_r2(cp, ["PB9101", "PB9102", "PB9103"], nd, False, tmp, areas)
        assert [x[0] for x in w] == ["PB9101", "PB9102"] and tail == ["PB9103"], (w, tail)
        assert s["stale-path"][0].startswith("s1--architecture--f1#3") and s["not upheld: refuted"] and s["not upheld: leads"], s
        with open(os.path.join(nd, "PB9101.md"), encoding="utf-8") as fh:
            a = fh.read()
        # C3: two finders' findings of one mechanism are ONE note carrying both ids, every file and the higher severity
        assert "r2_ids: s1--architecture--f1#1, s1--architecture--f2#1" in a and "- `src/U.cs:1-9` (whole: " in a, a
        assert "**Also found as**" in a and "the same split, seen from the far end" in a and "severity: MAJOR" in a, a
        assert "kind: analysis" in a and 'cluster: ["PB1754"]' in a and "r2_members: N.T.F" in a, a
        assert "census_refs: R0-0001" in a and "census_ids:" not in a, a   # never claims a census finding's filing key
        assert "- `src/T.cs:10-90` (`N.T.F`)" in a and "**Moves or changes:** `N.T.F`." in a and "Extract:" in a, a
        assert "area: architecture" in a and "skeptics rule upheld, scenario upheld, site refuted" in a and "spec_refs: []" in a
        with open(os.path.join(nd, "PB9102.md"), encoding="utf-8") as fh:
            dn = fh.read()
        assert "kind: defect" in dn and "wrong_answer: true" in dn and "area: binding" in dn and "severity: MAJOR" in dn, dn
        assert "process_only: false" in dn and "**Moves or changes" not in dn and 'spec_refs: ["14.9.8.4"]' in dn, dn
        parsed = work.parse_frontmatter(a)
        assert parsed and parsed["kind"] == "analysis" and parsed["status"] == "open", parsed
        back = scan_r2(nd)["PB9101"]
        assert back["wave_kind"] == "extract" and back["members"] == ["N.T.F"] and "src/T.cs:10-90" in back["sites"], back
        w2, s2, _ = file_r2(cp, ["PB9104", "PB9105"], nd, False, tmp, areas)
        assert not w2 and sorted(s2["already-filed"]) == sorted([rec(1)["id"], dup["id"], d["id"]]), (w2, s2)
        # the notes branch's review R1-1: an id is numbered within its shard, so a review at ANOTHER pin reuses it for
        # another finding; the id filed at the first pin never hides it (the filed key is (pin, id))
        repinned = rec(1, sites=["src/T.cs:200-210 (N.T.Other)"], members=["N.T.Other"], rule="another rule",
                       target="another target", title="another mechanism")
        with open(cp, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(dict(batch, pin="0123456789abcdef", upheld=[repinned], mechanisms=[mech(repinned["id"])],
                           refuted=[], leads=[]), fh)
        w_rp, s_rp, _ = file_r2(cp, ["PB9199"], nd, True, tmp, areas)   # dry run: the note is not written
        assert [x[0] for x in w_rp] == ["PB9199"] and "already-filed" not in s_rp, (w_rp, s_rp)
        # a note whose title names no pin holds the id as filed at EVERY pin, under its own skip reason (review R2-3)
        with open(os.path.join(nd, "PB9198.md"), "w", encoding="utf-8", newline="\n") as fh:
            fh.write('---\ntitle: "PB9198 — Unify: an old note"\nid: PB9198\nstatus: open\n---\n\nr2_ids: %s\n' % repinned["id"])
        w_up, s_up, _ = file_r2(cp, ["PB9197"], nd, True, tmp, areas)
        assert not w_up and s_up.get("filed in a note that names no pin (confirm it is this finding)") == [
            "%s -> PB9198" % repinned["id"]], (w_up, s_up)
        os.remove(os.path.join(nd, "PB9198.md"))
        with open(cp, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(batch, fh)
        # a LATER batch finds the same mechanism: its id joins the existing note, no second note
        later = rec(7, id="s9--duplication--f1#7", pair="s9--duplication", sites=["src/T.cs:50-60 (N.T.F)"])
        with open(cp, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(dict(batch, upheld=[later], mechanisms=[mech(later["id"])], refuted=[], leads=[]), fh)
        w3, s3, tail3 = file_r2(cp, ["PB9106"], nd, False, tmp, areas)
        with open(os.path.join(nd, "PB9101.md"), encoding="utf-8") as fh:
            a2 = fh.read()
        assert not w3 and tail3 == ["PB9106"] and s3["merged into an existing note"] == ["s9--duplication--f1#7 -> PB9101"], s3
        assert "r2_ids: s1--architecture--f1#1, s1--architecture--f2#1, s9--duplication--f1#7" in a2 and \
            "**Also found as** `s9--duplication--f1#7`" in a2, a2
        # a QUOTED terminal status is terminal, as work.py reads it (kb/Work PB3196): the later finding is not merged
        # into a note the register calls landed
        with open(os.path.join(nd, "PB9101.md"), "w", encoding="utf-8", newline="\n") as fh:
            fh.write(a2.replace("\nstatus: open\n", '\nstatus: "landed"\n', 1))
        assert scan_r2(nd)["PB9101"]["status"] == "landed", scan_r2(nd)["PB9101"]
        last = rec(6, id="s8--duplication--f1#6", pair="s8--duplication", sites=["src/T.cs:70-75 (N.T.F)"])
        with open(cp, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(dict(batch, upheld=[last], mechanisms=[mech(last["id"])], refuted=[], leads=[]), fh)
        w4, s4, _ = file_r2(cp, ["PB9107"], nd, False, tmp, areas)
        assert not w4 and list(s4) == ["same mechanism as a landed note (confirm its landing fixed this finding, else file it)"] \
            and list(s4.values()) == [["%s -> PB9101" % last["id"]]], s4
        # PB3259: a landed note of ANOTHER mechanism (it shares one member and a site, its rule and target differ) never
        # absorbs a finding: the finding is filed as a note of its own
        other = rec(5, id="s7--code--f1#5", pair="s7--code", sites=["src/T.cs:55-58 (N.T.F)"],
                    members=["N.T.F", "N.T.Cache.Dispose", "N.T.Cache.Evict"], rule="a cache is disposed on every path",
                    target="Dispose the cache in a finally block")
        with open(cp, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(dict(batch, upheld=[other], mechanisms=[mech(other["id"])], refuted=[], leads=[]), fh)
        w5, s5, _ = file_r2(cp, ["PB9108"], nd, False, tmp, areas)
        assert [x[0] for x in w5] == ["PB9108"] and list(s5) == [], (w5, s5)
        # PB4080: the note the writer emits reads back through work.py's site reader with its members, and a symbol that
        # names no member (or a code file with none) claims the file whole WITH its reason, the one form the register accepts
        with open(os.path.join(nd, "PB9108.md"), encoding="utf-8") as fh:
            read_back = work.note_sites(fh.read(), roots=("src",))
        assert read_back.members == {"src/T.cs": ("N.T.F",)} and not read_back.unnamed, read_back
        lines = [site_line("src/A.cs:5-9", "src/A.cs", "A.B, C, ENTER arm"), site_line("src/A.cs:3", "src/A.cs", "no member here"),
                 site_line("src/A.cs", "src/A.cs", None), site_line("docs/D.md", "docs/D.md", None)]
        assert lines == ["- `src/A.cs:5-9` (`A.B`, `C`; ENTER arm)", "- `src/A.cs:3` (whole: no member here)",
                         "- `src/A.cs` (whole: " + WHOLE_FILE_REASON + ")", "- `docs/D.md`"], lines
        whole = work.note_sites("**Sites:**\n" + "\n".join(lines[1:3]) + "\n", roots=("src",))
        assert whole.members == {} and whole.unnamed == () and whole.paths == ("src/A.cs",), whole
        named = work.note_sites("**Sites:**\n" + lines[0] + "\n", roots=("src",))
        assert named.members == {"src/A.cs": ("A.B", "C")}, named
        # a member the file does not declare is prose, never a code span `work.py check` would refuse as no unit
        gone = site_line("src/T.cs:5", "src/T.cs", "N.T.Gone, N.T.F", pathlib.Path(tmp))
        assert gone == "- `src/T.cs:5` (`N.T.F`; N.T.Gone is declared by no unit of the file)", gone
        assert site_line("src/T.cs:5", "src/T.cs", "N.T.Gone", pathlib.Path(tmp)).startswith("- `src/T.cs:5` (whole: N.T.Gone"), gone
        assert not work.note_sites("**Sites:**\n" + gone + "\n", roots=("src",), repo=pathlib.Path(tmp)).undeclared
    print("self-test R2 OK")


def stage(root):
    """The self-test's scratch tree as a git repository with every file staged: `work.named_missing_paths` reads the
    git index, so a planted file exists for it only once staged."""
    sys.path.insert(0, os.path.join(REPO, "scripts"))
    from scratch_repo import ScratchRepo  # noqa: PLC0415  (scripts/: the one scratch-repository fixture)
    repo = ScratchRepo(root) if os.path.isdir(os.path.join(root, ".git")) else ScratchRepo.init(root)
    repo.git("add", "-A")


def self_test():
    fixture = {"findings": [
        {"kind": "dead-artifact", "wave": "delete", "class": "root-file", "site": "x.txt", "rule": "r",
         "scenario": "no live caller names x.txt", "target": "delete it", "id": "R0-9001"},
        {"kind": "folder-namespace", "wave": "move-rename", "site": "src/A/B", "rule": "r", "scenario": "s",
         "measure": {"disagreements": ["N.A != N.A.B"]}, "target": "t", "id": "R0-9002"},
        {"kind": "god-class", "wave": "extract", "site": {"type": "N.T", "files": ["src/T.cs"]}, "rule": "r",
         "scenario": "s", "measure": {"lines": 900, "members": 40}, "target": "t", "id": "R0-9003"},
        {"kind": "god-class", "wave": "extract", "site": {"type": "N.U", "files": ["src/U.cs", "src/U.X.cs"]},
         "rule": "r", "scenario": "s", "measure": {"lines": 800, "members": 30}, "target": "t", "id": "R0-9004"},
        {"kind": "dead-artifact", "wave": "delete", "class": "src-file", "site": "src/Claimed.cs", "rule": "r",
         "scenario": "s", "target": "delete it", "id": "R0-9005"}]}
    with tempfile.TemporaryDirectory() as tmp:
        fp = os.path.join(tmp, "abcdef0123456.findings.json")
        with open(fp, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(fixture, fh)
        nd = os.path.join(tmp, "Work")
        os.mkdir(nd)
        pool = ["PB9001", "PB9002", "PB9003", "PB9004"]
        w1, s1, tail, _ = file_notes(fp, pool, nd, False)
        assert len(w1) == 3 and tail == ["PB9004"] and "god-class" in s1, (w1, s1)
        w2, s2, _, _ = file_notes(fp, pool[3:], nd, False)
        assert not w2 and len(s2["already-filed"]) == 3, (w2, s2)
        assert sorted(os.listdir(nd)) == ["PB9001.md", "PB9002.md", "PB9003.md"]
        with open(os.path.join(nd, "PB9001.md"), encoding="utf-8", newline="") as fh:
            text = fh.read().replace("\r\n", "\n")
        expect_tail = work_editions.seeded(frontmatter("PB9001 — Delete: 1 dead root-file artifact(s) in (repository root) "
                                                       "(census R0-9001 at abcdef012)", "PB9001"))
        assert text.startswith(expect_tail), text[:900]
        assert "census_ids: R0-9001" in text and "**Target:** delete it" in text

        # god-class: filed only with --targets, refused without a record, idempotent on census_ids
        gt = {"schema": 2, "targets": {
            "R0-9003": {"targets": ["T1", "T2"], "seam": "S", "order": "C+B", "order_text": "C then B",
                        "blocked_by": ["PB9100", "R69"], "note": ""},
            "R0-9004": {"targets": ["V1", "V2", "V3"], "seam": "S0", "order": "B", "order_text": "B",
                        "blocked_by": ["PB9100", "R69"], "note": "", "removes": [["N.C", "N.D", 4]],
                        "steps": [{"target": "V1", "seam": "S1", "files": ["src/U.cs"]},
                                  {"target": "V2", "files": ["src/U.X.cs"], "blocked_by": ["T-one"]},
                                  {"target": "V3", "blocked_by": ["PB9101"], "note": "last",
                                   "removes": [["N.E", "N.F", 1]]}]}},
            "designed": [{"key": "T-one", "wave": "move-rename", "what": "move W to the model", "sites": ["`src/W.cs:3`"],
                          "removes": [["N.A", "N.B", 2]], "targets": ["W in N.Model"], "seam": "W", "order": "B",
                          "order_text": "B", "blocked_by": ["R0-9003", "R69"], "model": "Sonnet",
                          "claims": [{"file": "src/Claimed2.cs", "kinds": ["dead-artifact"]}]},
                         {"key": "T-two", "wave": "grammar", "what": "regroup", "sites": ["`g.g4`"],
                          "targets": ["G"], "seam": "G", "order": "A", "order_text": "A",
                          "blocked_by": ["R0-9004#last"]}]}
        try:
            file_notes(fp, ["PB9003", "PB9004"], nd, True, {"targets": {}})
            raise AssertionError("a god-class finding without a targets record was filed")
        except SystemExit as e:
            assert "R0-9004" in str(e) or "R0-9003" in str(e), e
        fixture["findings"].append({"kind": "dead-artifact", "wave": "delete", "class": "src-file",
                                    "site": "src/Claimed2.cs", "rule": "r", "scenario": "s", "target": "t",
                                    "id": "R0-9006"})
        with open(fp, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(fixture, fh)
        for rel in ("src/U.cs", "src/U.X.cs", "src/W.cs", "src/Claimed2.cs"):   # the targets file's paths exist
            os.makedirs(os.path.join(tmp, "src"), exist_ok=True)
            open(os.path.join(tmp, rel), "w", newline="\n").close()
        os.remove(os.path.join(tmp, "src/W.cs"))
        stage(tmp)   # the existence rule reads the committed tree (work.tracked_paths), never the filesystem
        try:
            file_notes(fp, ["PB9004"], nd, True, gt, path_root=tmp)
            raise AssertionError("a targets file naming a missing path filed")
        except SystemExit as e:
            assert "src/W.cs" in str(e), e
        open(os.path.join(tmp, "src/W.cs"), "w", newline="\n").close()
        stage(tmp)
        pool3 = ["PB9004", "PB9005", "PB9006", "PB9007", "PB9008", "PB9009", "PB9010"]
        w3, s3, tail3, r3 = file_notes(fp, pool3, nd, False, gt, path_root=tmp)
        assert [x[0] for x in w3] == pool3[:6], w3
        assert [x[1] for x in w3] == ["god-class", "god-class", "god-class-step", "god-class-step", "designed",
                                      "designed"], w3
        assert tail3 == ["PB9010"] and s3["claimed-by-design"] == ["R0-9006"] and not r3, (tail3, s3, r3)

        def read(n):
            with open(os.path.join(nd, n + ".md"), encoding="utf-8", newline="") as fh:
                return fh.read().replace("\r\n", "\n")
        g = read("PB9004")
        assert 'blocked_by: ["PB9100", "R69"]' in g and "\nblocked:" not in g, g[:900]   # derived, never stored (PB3389)
        assert "**Seam:** S." in g and "T1; T2" in g and "census_ids: R0-9003" in g and "Extract:" in g
        assert "**Blocked by:** PB9100, R69 (" in g          # body and frontmatter come from one list
        u = read("PB9005")
        assert "step 1 of 3: V1" in u and "**Seam:** S1." in u and "3 PB9007" in u, u
        assert "V2" not in u and "V3" not in u, u      # a class note never claims a later step's target (E6)
        assert "- `src/U.X.cs`" in u and "The files this step edits" in u and "`N.C → N.D` 4" in u, u
        assert "**Its file set is computed, never listed**" in u and "every type its Sites declare" in u, u
        assert "**Removes" in read("PB9007") and "`N.E → N.F` 1" in read("PB9007")
        s2_ = read("PB9006")
        assert 'blocked_by: ["PB9005", "PB9008"]' in s2_ and "design_keys: R0-9004#2" in s2_, s2_
        assert "- `src/U.X.cs`" in s2_ and "- `src/U.cs`" not in s2_ and "**Seam:** S0." in s2_, s2_
        assert 'blocked_by: ["PB9006", "PB9101"]' in read("PB9007")
        t1 = read("PB9008")
        assert 'blocked_by: ["PB9004", "R69"]' in t1 and "`N.A → N.B` 2" in t1 and "Move/rename:" in t1, t1
        assert 'blocked_by: ["PB9007"]' in read("PB9009")   # R0-9004#last
        # a second run files nothing, and --rerender rewrites only a note whose record changed
        w4, s4, _, r4 = file_notes(fp, ["PB9011"], nd, False, gt, rerender=True, path_root=tmp)
        assert not w4 and not r4 and len(s4["already-filed"]) == 5, (w4, s4, r4)
        gt["designed"][0]["seam"] = "W2"
        gt["targets"]["R0-9003"]["blocked_by"] = ["PB9100"]
        # a QUOTED `status: "open"` is open, as work.py reads it (kb/Work PB3196): the note is re-rendered, not skipped
        quoted = read("PB9008").replace("\nstatus: open\n", '\nstatus: "open"\n', 1)
        assert '\nstatus: "open"\n' in quoted, quoted[:400]
        with open(os.path.join(nd, "PB9008.md"), "w", encoding="utf-8", newline="\n") as fh:
            fh.write(quoted)
        _, _, _, r5 = file_notes(fp, ["PB9011"], nd, False, gt, rerender=True, path_root=tmp)
        assert r5 == ["PB9004", "PB9008"], r5
        assert "**Seam:** W2." in read("PB9008") and 'blocked_by: ["PB9100"]' in read("PB9004")
        # a reference that resolves to nothing is refused
        gt["designed"][1]["blocked_by"] = ["T-missing"]
        try:
            file_notes(fp, ["PB9011"], nd, True, gt, rerender=True, path_root=tmp)
            raise AssertionError("an unresolved reference rendered")
        except SystemExit as e:
            assert "T-missing" in str(e), e
        # PB4080's sweep: no census note the writer renders names a code file bare (work.py check refuses it as a
        # whole-file claim); a designed note's sites are the targets file's own spans, authored, not rendered
        for name in sorted(os.listdir(nd)):
            if "\ndesign_keys: T-" in read(name[:-3]):
                continue
            bare =work.note_sites(read(name[:-3]), roots=("src",)).unnamed
            assert not bare, (name, bare)

        # DESIGN-architecture-review §8.2 rules 2-3 (kb/Work PB2351): one note per (kind, folder), filed only with
        # --targets, a claimed file skipped as claimed-by-design, and a claim on a path the tree lacks refused.
        def layout(rid, kind, path):
            return {"kind": kind, "wave": "move-rename", "site": {"files": [path], "types": ["N.A", "N.B"]},
                    "measure": {"publicTypes": 2}, "rule": "r", "scenario": "s", "target": "t", "id": rid}
        lf = os.path.join(tmp, "fedcba9876543.findings.json")
        with open(lf, "w", encoding="utf-8", newline="\n") as fh:
            json.dump({"findings": [layout("R0-9101", "multi-type-file", "src/L/A.cs"),
                                    layout("R0-9102", "multi-type-file", "src/L/B.cs"),
                                    layout("R0-9103", "misnamed-file", "src/L/A.cs"),
                                    layout("R0-9104", "multi-type-file", "src/M/A.cs"),
                                    layout("R0-9105", "misnamed-file", "src/Bound/Tree.cs")]}, fh)
        ld = os.path.join(tmp, "Layout")
        os.mkdir(ld)
        lw, ls, _, _ = file_notes(lf, ["PB9201"], ld, True)
        assert not lw and ls == {"layout-needs-targets": ["R0-9101", "R0-9102", "R0-9103", "R0-9104", "R0-9105"]}, ls
        lt = {"schema": 2, "targets": {}, "designed": [
            {"key": "T-tree", "wave": "move-rename", "what": "split Tree.cs", "sites": ["`src/Bound/Tree.cs`"],
             "targets": ["one file per root"], "seam": "the roots", "order": "A", "order_text": "A", "blocked_by": [],
             "claims": [{"file": "src/Bound/Tree.cs", "kinds": ["multi-type-file", "misnamed-file"]}]}]}
        try:
            file_notes(lf, ["PB9201", "PB9202", "PB9203", "PB9204"], ld, True, lt, path_root=tmp)
            raise AssertionError("a claim on a path the tree lacks filed")
        except SystemExit as e:
            assert "src/Bound/Tree.cs" in str(e), e
        for rel in ("src/L/A.cs", "src/L/B.cs", "src/M/A.cs", "src/Bound/Tree.cs"):
            os.makedirs(os.path.dirname(os.path.join(tmp, rel)), exist_ok=True)
            open(os.path.join(tmp, rel), "w", newline="\n").close()
        stage(tmp)
        lw, ls, ltail, _ = file_notes(lf, ["PB9201", "PB9202", "PB9203", "PB9204", "PB9205"], ld, False, lt,
                                      path_root=tmp)
        assert [(x[0], x[1]) for x in lw] == [("PB9201", "multi-type-file"), ("PB9202", "misnamed-file"),
                                              ("PB9203", "multi-type-file"), ("PB9204", "designed")], lw
        assert ls == {"claimed-by-design": ["R0-9105"]} and ltail == ["PB9205"], (ls, ltail)
        with open(os.path.join(ld, "PB9201.md"), encoding="utf-8") as fh:
            m = fh.read()
        assert "census_ids: R0-9101, R0-9102" in m and "Move/rename: 2 multi-type file(s) in src/L" in m, m[:600]
        assert "- `src/L/A.cs` (whole: " in m and "- `src/L/B.cs` (whole: " in m and "NEEDS-OPUS" in m, m
        assert not work.note_sites(m, roots=("src",)).unnamed, m
        with open(os.path.join(ld, "PB9202.md"), encoding="utf-8") as fh:
            assert "1 misnamed file(s) in src/L (DESIGN-architecture-review §8.2 rule 3)" in fh.read()
    print("self-test OK")
    self_test_r2()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("findings", nargs="?")
    ap.add_argument("--ids")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--notes-dir", default=NOTES_DIR)
    ap.add_argument("--targets", help="the design record of DESIGN-architecture-review §8 (schema 2, see the module "
                                      "doc), docs/rearchitecture/evidence/arch-census/targets/<sha>.json")
    ap.add_argument("--rerender", action="store_true", help="with --targets: rewrite every open note the targets file "
                                                            "renders whose text differs from it")
    ap.add_argument("--r2", metavar="COLLECTED", help="file the UPHELD findings of an R2 batch (r2_collect.py's "
                                                      "collected.json) as PB1754 notes; ids from --ids, else alloc.py")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    if a.r2:
        pool = parse_ranges(a.ids) if a.ids else None   # no --ids: exactly as many as needed, from alloc.py
        written, skipped, tail = file_r2(a.r2, pool, a.notes_dir, a.dry_run)
        for nid, wave, title in written:
            print("%s%s  %s" % ("(dry) " if a.dry_run else "", nid, title))
        print("notes: %d" % len(written))
        for k, v in sorted(skipped.items()):
            print("not filed [%s]: %d (%s)" % (k, len(v), ", ".join(v[:6]) + (" ..." if len(v) > 6 else "")))
        print("unused ids: %s" % (", ".join(tail) if tail else "none"))
        return 0
    if not a.findings or not a.ids:
        ap.error("findings file and --ids are required")
    targets = None
    if a.targets:
        with open(a.targets, encoding="utf-8") as fh:
            targets = json.load(fh)
    written, skipped, tail, rewritten = file_notes(a.findings, parse_ranges(a.ids), a.notes_dir, a.dry_run, targets,
                                                   a.rerender)
    counts = {}
    for _, kind, _t in written:
        counts[kind] = counts.get(kind, 0) + 1
    for nid, kind, title in written:
        print("%s%s  %s" % ("(dry) " if a.dry_run else "", nid, title))
    print("notes: %d  by kind: %s" % (len(written), json.dumps(counts, sort_keys=True)))
    if a.rerender:
        print("re-rendered: %d%s" % (len(rewritten), (" (" + ", ".join(rewritten) + ")") if rewritten else ""))
    for k, v in sorted(skipped.items()):
        print("not filed [%s]: %d (%s)" % (k, len(v), NOT_FILED.get(k, "")))
    print("unused ids: %s" % (("%s..%s (%d)" % (tail[0], tail[-1], len(tail))) if tail else "none"))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
