#!/usr/bin/env python3
"""gate_audits.py - THE GATE'S AUDITS (docs/rearchitecture/DESIGN-orchestrator-loop.md section 16.5): the list
(`AUDITS`), which lane runs which, what they need first, the CI invariant over them (`ci_audits_not_in_gate`) and the ONE SHAPE audit
(`gate.py --audit-shape`)."""
from __future__ import annotations

import re
import subprocess
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]


#: ⛔ THE AUDITS, in order — THE list for the gate (build-local.ps1 and .sh carry no copy); battery.sh PHASE
#: -1 and CI's `audits` job run the same scripts. A wrong § is the one defect no test can catch, and each costs about a
#: second. None needs a build or a test result, so they start FIRST and run BESIDE the build and the legs (not as a
#: serial valley ahead of the slot): a red one STOPS the test hosts and ends the gate RED, and a full lane that finds
#: one before the slot, the build or a leg has started never starts it (an audit-only red found after a whole ~6-min
#: population is the waste this avoids). They run OUTSIDE the gate slot: the slot rations builds and test hosts, not
#: reading the tree. They run CONCURRENTLY, each its own process with its output captured and printed whole, so the
#: phase costs its slowest audit, not their sum.
#: ⛔ AND THE FIRST RED STOPS THE REST: the moment one audit exits non-zero, every audit still running
#: is stopped — its whole process tree, so the self-test runner's children go with it — and reported STOPPED, never
#: RED, so a red found in seconds is the verdict in seconds, not after the self-tests. A stopped self-test run loses
#: nothing: every self-test that finished has recorded its PASS, which the re-gate reuses; the rest run then.
#: ⛔ A RED SELF-TEST IS SAID AT ONCE: the runner says each self-test that ends RED the moment it ends (self_tests.py,
#: THE RED FILE), and the gate prints its line and stops the test hosts then, as for an audit that ends RED. It is no
#: audit's end, so it stops no audit: the runner runs on to its end and its block names every red self-test; a runner
#: an audit's red stops after it said a red has judged the tree, so it is RED, never STOPPED (gate_host.Host.audits).
#: ⛔ SELF-TESTS is EVERY script self-test, found by discovery (scripts/self_tests.py) — never a self-test
#: named here by hand: this tuple once named five while eleven orchestrator self-tests ran in no gate at all. The few
#: that read the BUILT assemblies run beside the test hosts of a gate that builds (`self_tests.py --built`,
#: `Host.built_self_tests`). Both halves run ONLY WHEN THE CHANGE TOUCHES A SCRIPT (`TOOLING_ONLY`, `Lane.tooling`; a
#: compiler data file a self-test reads sets only `Lane.reads_tooling`, CI's flag, kb/Work PB4409).
AUDITS = (
    ("CITATIONS", ["scripts/spec/audit_code_citations.py", "--check"]),
    ("DOC CITATIONS", ["scripts/spec/audit_doc_citations.py", "--check"]),
    ("EVIDENCE SUPERSESSION", ["scripts/spec/audit_evidence_supersession.py", "--check"]),
    ("RENDERED VIEWS", ["scripts/rendered_views.py", "--check"]),
    ("WITNESS LOSS", ["scripts/spec/audit_witness_loss.py", "--check"]),
    # PB5256: every HELD edition's catalog (inventory_schema.HELD, the schema's list, so a newly held
    # edition needs no line here) is this run's, and a reconciled edition's is complete (no finding), so a repair of a
    # transcription that is not regenerated cannot leave a stale denominator; an unreconciled edition's findings are its
    # catalog's, and a change of them is stale too.
    ("RULE CATALOGS", ["scripts/spec/extract_rule_catalog.py", "--held", "--check"]),
    # kb/Work PB5256: every older held edition's candidate pairing with its next edition is this run's, so the
    # adjudication of its change records starts from the catalogs as they are.
    ("LINEAGE CANDIDATES", ["scripts/spec/lineage.py", "--candidates", "--check"]),
    # every held edition with a lineage-screen trigger table has its screen current (the pending-clause
    # diff, the definitions, each trigger's flags) and the regression fixture's caught DIFFERENT pairs are all flagged.
    # What the table owes, and each stored record a flag now asks a new question, is printed, never red.
    ("LINEAGE SCREEN", ["scripts/spec/lineage_screen.py", "--check"]),
    # every read record of an older edition's rules interprets (the one normalization), every stored
    # change record whose source names one is that read's decision (a SAME its refuter upheld), and, at every older held
    # edition (kb/Work PB5675), every KEPT row's own witness (its test-ref) is a suite case that runs there, of the kind
    # its rule needs: a narrowed or moved witness is red, by row and case.
    ("LINEAGE READS", ["scripts/spec/lineage_reads.py", "--check"]),
    # every code read of an older edition's rule (the tracked record of a reader's and a refuter's read on the
    # code at the rule's own edition) parses to its shape, names a rule of the edition, cites its own text in citations that
    # check, holds its parts as imported, and, contradicted, names its mechanism's note. Stale, undecided and owed are printed.
    ("CODE READS", ["scripts/spec/code_reads.py", "--check"]),
    # the LANDING's code-read check (`enqueue.CHECKS`'
    # code_read_landing.py) refuses a change that moves the code a stored code read names or changes the rule text it
    # covers, which CODE READS above only prints. A GREEN gate would otherwise be spent before `enqueue.py land` refuses
    # it; here it is red in the implementer's audits-only run and in a train's pre-check,
    # where its red names the member's path. BASE_SCOPED: measured from the gate's base.
    ("CODE READ LANDING", ["scripts/spec/code_read_landing.py"]),
    # the LANDING's edges check (`enqueue.CHECKS`' edges_landing.py) refuses a change that adds a pair to a tolerated row
    # of the architecture edges file, or adds a row, without recording a census, which no other audit or test sees
    # (DESIGN-architecture-review §8.1 "The landing of a pair"). BASE_SCOPED: measured from the gate's base.
    ("EDGES LANDING", ["scripts/arch/edges_landing.py"]),
    # the LANDING's comment-history check (`enqueue.CHECKS`' comment_history.py added) refuses a history mark on a comment
    # line the change adds or changes (kb/Work PB6973: code comments carry no change history); a mark on a line the change
    # leaves alone is not counted. BASE_SCOPED: measured from the gate's base.
    ("COMMENT HISTORY ADDED", ["scripts/comment_history.py", "added"]),
    # "the file only shrinks" for every pin and baseline the registry-shape rule names (its declaration,
    # tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json): an entry the change adds carries its decision, in the entry, in
    # place of a ceiling or a count a merge can corrupt (DESIGN-landing-pipeline.md section 5.4). BASE_SCOPED: measured
    # from the gate's base.
    ("PIN GROWTH", ["scripts/pin_growth.py"]),
    # every test accepted at 85 has a points record measured from its text, the catalog and the reading
    # (coverage.py --record), else `suite_status.py --edition 85` reads ERROR. The landing's check (`enqueue.CHECKS`) repeats it on the merged head.
    ("POINTS RECORD 85", ["conformance-suite/harness/coverage.py", "--edition", "85", "--check"]),
    # PB5256: the independent count critic, every held ISO edition: each rule block holds exactly the
    # ordinals its transcription prints, but where the catalog records a finding that explains the difference.
    ("CATALOG COVERAGE", ["scripts/spec/audit_catalog_coverage.py", "--held", "--check"]),
    # each held edition's inventory is a VIEW (its catalog joined with its store of adjudications), and
    # what the view refuses (an adjudication of a dropped rule, a copied catalog field or state, an adjudication decided
    # against other text) and an older edition's illegal change record are refused here, in every lane.
    ("INVENTORY VIEW", ["scripts/spec/inventory_view.py", "--check"]),
    # every edition gate of the compiler (a construct catalogue window, a grammar version predicate) rests on
    # an edge the rule lineage proves: a start on a NEW or CHANGED rule, an end on a REMOVED or CHANGED one.
    ("EDITION GATES", ["scripts/spec/edition_gates.py", "--check"]),
    # a 2023 rule's citation at COBOL-85 is the lineage's (RuleChains.g.cs, generated from the 1985 change
    # records and held equal to them), and no call site writes by hand the 1985 rule the chain derives.
    ("RULE CHAINS", ["scripts/spec/rule_chains.py", "--check"]),
    ("SPEC CORRECTIONS", ["scripts/spec/verify_publishable.py"]),
    # the 1985 transcription is publishable and agrees with its reconciliation ledger (LEDGER-1985.json).
    ("SPEC CORRECTIONS 1985", ["scripts/spec/verify_publishable.py", "--edition", "1985"]),
    # kb/Work PB6135: the committed PDF text-layer diff of each paged transcription (TEXT-LAYER-DIFF-<edition>.json) was
    # measured from the Markdown, the ledger, the readers' verdicts (TEXT-LAYER-RESIDUAL-VERDICTS.json), the script and, for
    # 2002, the converter's reader (text_layer.py) as they are; a change of any of them without a re-run is RED,
    # naming the command. It reads no PDF. What the result leaves for a reader is printed (`--require-zero` closes the
    # gap), never red here. LOCAL GATE ONLY: CI's `audits` job does not run it (no PDF there to re-measure after a
    # Markdown edit; the re-run needs the private submodule and tesseract), so a merge cannot turn CI red on it; a branch
    # editing that Markdown re-runs `text_layer_diff.py --edition <edition> --arbitrate` before its gate.
    ("TEXT LAYER DIFF 1985", ["scripts/spec/text_layer_diff.py", "--edition", "1985", "--check"]),
    ("TEXT LAYER DIFF 2002", ["scripts/spec/text_layer_diff.py", "--edition", "2002", "--check"]),
    ("LINE ENDINGS", ["scripts/line_endings.py", "--check"]),
    # a byte-level fact about the committed tree, an audit so that no test reads every path.
    ("CONFLICT MARKERS", ["scripts/conflict_markers.py", "--check"]),
    # no two tracked paths (or directories above them) differ only in letter case, which a case-insensitive
    # checkout folds into one and Linux keeps apart. A fact about the committed tree's names, an audit like CONFLICT MARKERS.
    ("CASE COLLISIONS", ["scripts/case_collisions.py", "--check"]),
    # every tracked file under `.githooks/` is 100755 in the index, the mode Linux git needs to run a hook
    # (Windows ignores the mode, so a 100644 hook passes the local gate and is skipped on Linux). A fact about the committed tree.
    ("HOOK MODES", ["scripts/hook_modes.py", "--check"]),
    # the public-API baselines list no symbol twice (RS0025 fails the Release build on one) and every
    # Unshipped one is in ordinal order, the one order that lets plain git merge two branches' new symbols; the module's `--write`
    # is the fixer. A byte-level fact about the committed tree, an audit like CONFLICT MARKERS.
    ("PUBLIC API BASELINES", ["scripts/public_api_baselines.py", "--check"]),
    # no compiler test reads a Markdown file (owner), so what a document says about the compiler
    # or about another document is checked HERE, in every lane: the documentation audits (scripts/doc_audits.py), and the two
    # register audits that were Unit tests running these scripts to read docs/CONFORMANCE.md.
    ("DOC AUDITS", ["scripts/doc_audits.py", "--check"]),
    # docs/OWNER_RULES.md: each owner rule names ONE enforcing function and a property test that exist, and a second
    # enforcer has its defect note (kb/Work PB6982 rule 4).
    ("OWNER RULES", ["scripts/owner_rules.py", "--check"]),
    ("ARCH SUBSYSTEMS", ["scripts/arch/r2_subsystems.py", "--check"]),
    ("ANNEX A.1 REGISTER", ["scripts/spec/audit_annex_a1.py", "--check"]),
    ("DERIVATION REGISTER", ["scripts/spec/audit_derivations.py", "--check"]),
    # the committed NIST-85 crosswalk files agree with the NIST programs, the catalog and the mechanical map.
    ("NIST-85 CROSSWALK", ["conformance-suite/harness/crosswalk.py", "--check"]),
    # the 2023 store's row fields are the seed of row_fields.py with the reviewers' decisions over it, and each
    # cites words its rule's text carries; a row decided outside the decisions file, or a new catalog rule, is named here.
    ("ROW FIELDS", ["scripts/spec/row_fields.py", "--check"]),
    # the 85|2002 register of content variants: every change item the 2002 text and Table 7 print is judged once, each variant
    # quotes both editions (every citation checked), and an independent refuter's verdict stands beside each item.
    ("VARIANTS 85-2002", ["scripts/spec/audit_variants.py", "--check"]),
    # every 1985 figure verdict names the block of the transcription its page and ordinal say; it reads no
    # PDF, so the gate runs it where `sweep_figures.py --edition 1985 --check` (which measures the scan) cannot.
    ("FIGURE VERDICTS 1985", ["scripts/spec/sweep_figures.py", "--edition", "1985", "--identity"]),
    # THE lanes' classification against the tree (every entry names a tracked path; every script
    # the build or a compiler test is seen to read is CODE_READS), a question over the committed tree, so an audit.
    ("INERT LANE", ["scripts/inert_lane.py", "check"]),
    # kb/Work PB5218: every repository read a test assembly's sources spell lies in its target's declared inputs
    # (scripts/build_targets.json), so a target found up to date at its key cannot have read a path its key left out.
    ("BUILD TARGETS", ["scripts/buildgraph.py", "check"]),
    # kb/Work PB3022: the gate has ONE shape, so no live line names a mode; a question over the committed tree.
    ("ONE SHAPE", ["scripts/gate.py", "--audit-shape"]),
    # kb/Work PB3575: every diagnostic code is COBOL####; the rename's own rules, asked as a question over the committed
    # tree, an audit for the reason CONFLICT MARKERS is one.
    ("DIAGNOSTIC PREFIX", ["scripts/rename_diagnostic_prefix.py", "--check"]),
    # kb/Work PB3837: the code carries the product's name; the rename's own audit over the committed tree, for the same reason.
    ("RETIRED NAMES", ["scripts/rename_retired_names.py", "--check"]),
    ("SELF-TESTS", ["scripts/self_tests.py"]),
    # the CI invariant: CI's `audits` job runs these two, so the gate runs them too, or a `blocked: true` the work
    # register refuses would go RED in CI behind a GREEN gate.
    ("WORK REGISTER", ["scripts/spec/work.py", "check"]),
    ("FLEET PRACTICES", [".claude/skills/workstream/check_practices.py"]),
    # DESIGN-conformance-suite.md §9: the conformance suite's generator refuses a malformed test
    # (its header, its rules, its control, its expected outputs, the portability lint) reading only the tree, so a
    # refused test is red here in a fraction of a second, long before the test hosts end.
    ("CONFORMANCE SUITE", ["conformance-suite/harness/generate.py", "--check"]),
)


#: ⛔ CI's `audits` JOB IS A MATRIX OF THESE GROUPS: one serial job of every audit would hold the merge group for the
#: whole list, so each group is one matrix leg (`matrix.group`) with its own runner. With CI_AUDIT_JOBS, a partition of
#: `AUDITS` by name: every audit is in exactly one group or one job of its own, and `ci_audit_group_findings` holds CI's
#: steps to it, so a new audit lands in exactly one leg and a step cannot run in a leg its audit is not in. Each audit is
#: placed by the time it takes (the rendered views 200 s, the code citations 97 s, the rest 20-30 s a step); no leg
#: runs past about five minutes.
AUDIT_GROUPS = {
    "views": ("RENDERED VIEWS", "INERT LANE", "BUILD TARGETS", "ONE SHAPE", "DIAGNOSTIC PREFIX", "RETIRED NAMES"),
    "citations": ("CITATIONS", "DOC CITATIONS", "EVIDENCE SUPERSESSION", "WITNESS LOSS", "DOC AUDITS", "WORK REGISTER",
                  "FLEET PRACTICES", "CONFORMANCE SUITE", "OWNER RULES"),
    "lineage": ("RULE CATALOGS", "LINEAGE CANDIDATES", "LINEAGE SCREEN", "LINEAGE READS", "CODE READS", "CODE READ LANDING",
                "CATALOG COVERAGE", "INVENTORY VIEW", "EDITION GATES", "RULE CHAINS", "POINTS RECORD 85"),
    "tree": ("SPEC CORRECTIONS", "SPEC CORRECTIONS 1985", "TEXT LAYER DIFF 1985", "TEXT LAYER DIFF 2002", "LINE ENDINGS",
             "CONFLICT MARKERS", "CASE COLLISIONS", "HOOK MODES", "PUBLIC API BASELINES", "ARCH SUBSYSTEMS", "ANNEX A.1 REGISTER", "DERIVATION REGISTER", "EDGES LANDING",
             "COMMENT HISTORY ADDED", "PIN GROWTH",
             "NIST-85 CROSSWALK", "ROW FIELDS", "VARIANTS 85-2002", "FIGURE VERDICTS 1985"),
}


#: ⛔ THE AUDITS CI RUNS IN A JOB OF THEIR OWN, never a leg of the `audits` matrix: SELF-TESTS is CI's
#: `linux-self-tests` job, the discovered Linux self-tests dealt to shards (`self_tests.py --shard K/N`) as
#: `windows-self-tests` deals the Windows ones, since one leg running them all would end minutes after every other job of
#: the merge group. The job runs the audit's script and the `audits` job does not (`ci_audit_group_findings`).
CI_AUDIT_JOBS = {"SELF-TESTS": "linux-self-tests"}


#: The audits-only run's verdict line (scripts/gate.py `audits_only`): what an implementer quotes before
#: READY and what the train's pre-check reads (scripts/orchestrator/train.py `parse_audits`), one spelling for both.
AUDITS_VERDICT = "=== GATE AUDITS: "
#: The named audits' line for a name the tree's gate has no audit of (scripts/gate.py `named_audits`), which the probe
#: reads as ABSENT (scripts/probe.py `audit_outcomes`): one spelling for both.
ABSENT_AUDIT = "=== {name}: ABSENT (no audit of this tree's gate is named so) ==="


#: ⛔ THE AUDITS THAT RUN ONLY WHEN THE CHANGE TOUCHES A SCRIPT (PB4409; scripts/lane_classification.py
#: `Lane.tooling`): a script, a workflow, a tool, an agent definition, a root manifest the self-tests read or any
#: .py/.ps1/.sh file. A compiler data file a self-test reads (lane_classification.py's TOOLING_READS) starts none here
#: (owner: "I see no reason why a compiler change should need to run script self-tests"); its first run is CI's.
#: The rest of the population is CI's: the merge group's `linux-self-tests` job runs every Linux self-test whatever the
#: change (a declared population reader and the DEVLOG/kb corpora are the named residue, lane_classification.py) and
#: `windows-self-tests` the Windows ones whenever the change touches a script or that data (`Lane.reads_tooling`). The recorded-inputs
#: reuse still lets a script change re-run exactly the self-tests that read it.
TOOLING_ONLY = ("SELF-TESTS",)


#: ⛔ THE AUDITS THAT READ ONLY WHAT THE CHANGE CHANGES (kb/Work PB5225): each is handed the change's cut point and its
#: measured tree (`--base <base> --tree <tree>`), the pair the lane is classified from. LINE ENDINGS read all 35,241
#: tracked files in every gate (13.2 s) although a file already on main was read when it landed; the full sweep is CI's
#: Linux `audits` job's, once per merge group, the backstop for a commit made outside git's attributes. A gate that has
#: no base or no measured tree (the full lane's fallback, `Host.lane`) runs them over everything.
CHANGE_SCOPED = ("LINE ENDINGS",)


#: THE AUDITS THAT JUDGE THE CHANGE FROM THE GATE'S BASE: each is handed `--base <base>` (it reads the
#: committed revisions, never the measured tree). Without a base the script's own default (origin/main) stands.
BASE_SCOPED = ("CODE READ LANDING", "EDGES LANDING", "COMMENT HISTORY ADDED", "PIN GROWTH")


#: ⛔ THE AUDITS WHOSE RED IS A TEST THAT FAILED, NOT A FINDING THAT NAMES ITS CAUSE:
#: a red self-test's lines name the test, the inputs changed since its newest PASS (`self_tests.py` `_report`) and the
#: files its traceback passed through, and none of them says which change broke it. A train's pre-check
#: (scripts/orchestrator/train.py `audit_offenders`) blames no member from such a red; the gate and its bisection decide it.
TEST_RUNS = ("SELF-TESTS",)


#: ⛔ WHAT AN AUDIT NEEDS IN THE TREE, made ready before any audit runs, exactly as CI's `audits` job makes it ready:
#: FLEET PRACTICES reads the pinned public skills submodule, which a fresh worktree does not have. A prerequisite that
#: fails is a RED and no audit runs. The self-test maps every command of CI's `audits` job to an AUDITS entry, to one of
#: these, or to its recorded reason for running elsewhere (`ci_audits_not_in_gate`), so the next audit CI gains reaches the gate.
AUDIT_PREREQUISITES = (
    ("PUBLIC SKILLS SUBMODULE", ["git", "submodule", "update", "--init", "tools/claude-skills"]),
)


#: ⛔ A CI AUDIT THAT IS NOT A TREE AUDIT, AND WHERE IT RUNS INSTEAD (the CI invariant): a script CI's `audits` job runs
#: that the gate does not would go RED in CI behind a GREEN gate, so the two lists are compared.
CI_AUDITS_ELSEWHERE = {
    "scripts/devlog.py": "a LANDING check, not a tree audit: an implementer's entry stays DEVLOG/pending-*.md until "
                         "enqueue.py stamps it, and `devlog.py check` refuses a pending entry, so it runs where every "
                         "landing passes (`enqueue.py checks`, exit 6) and in CI on a pull request or merge group",
}


#: CI's audits job runs at least this many `python3 <script>` commands, and makes this submodule ready: a reading that
#: finds fewer, or not it, read nothing.
CI_AUDITS_FLOOR, CI_AUDITS_SUBMODULE = 10, "tools/claude-skills"


CI_PYTHON_RE = re.compile(r"\bpython3?\s+(\S+\.py)\b")


CI_SUBMODULE_RE = re.compile(r"\bgit submodule update --init (\S+)")


def ci_audits_not_in_gate(workflow: str, audits=AUDITS, prerequisites=AUDIT_PREREQUISITES,
                          elsewhere: dict[str, str] = CI_AUDITS_ELSEWHERE, floor: int = CI_AUDITS_FLOOR,
                          submodule: str | None = CI_AUDITS_SUBMODULE) -> list[str]:
    """THE CI INVARIANT FOR THE AUDITS : every `python3 <script>` a code line of CI's `audits` job
    runs is a script of `audits` or recorded in `elsewhere`, every `git submodule update --init <path>` it runs is one of
    `prerequisites`, and every `elsewhere` entry is still run by the job. A reading under `floor` scripts, or one that
    does not see the job make `submodule` ready, read nothing, and is a finding."""
    from ci_workflow import job  # noqa: PLC0415 — this directory's: the one reader of a CI workflow's shape
    lines = [x.strip() for x in job(workflow, "audits").code_lines]
    scripts = list(dict.fromkeys(m.group(1) for x in lines for m in CI_PYTHON_RE.finditer(x)))
    submodules = list(dict.fromkeys(m.group(1) for x in lines for m in CI_SUBMODULE_RE.finditer(x)))
    gated = {c for _, cmd in audits for c in cmd[:1]}
    prepared = {cmd[-1] for _, cmd in prerequisites if cmd[:4] == ["git", "submodule", "update", "--init"]}
    bad = [f"CI's audits job runs only {len(scripts)} `python3 <script>` commands: the reading is broken"] \
        if len(scripts) < floor else []
    if submodule and submodule not in submodules:
        bad.append(f"CI's audits job no longer makes {submodule} ready: the reading is broken")
    bad += [f"CI's audits job runs {s} and the gate's AUDITS do not" for s in scripts if s not in gated | set(elsewhere)]
    bad += [f"CI's audits job makes the submodule {p} ready and the gate's AUDIT_PREREQUISITES do not"
            for p in submodules if p not in prepared]
    bad += [f"{s} is recorded as running elsewhere (CI_AUDITS_ELSEWHERE) but CI's audits job no longer runs it"
            for s in elsewhere if s not in scripts]
    return bad


#: The leg of the `audits` matrix each CI_AUDITS_ELSEWHERE script runs in (it is no gate audit, so no AUDIT_GROUPS entry names it).
CI_ELSEWHERE_GROUPS = {"scripts/devlog.py": "citations"}


CI_GROUP_RE = re.compile(r"matrix\.group\s*==\s*'([a-z]+)'")


def _runs_script(lines: list[str], script: str) -> bool:
    return any(m.group(1) == script for x in lines for m in CI_PYTHON_RE.finditer(x))


def ci_audit_group_findings(workflow: str, audits=AUDITS, groups: dict[str, tuple[str, ...]] = AUDIT_GROUPS,
                            elsewhere_groups: dict[str, str] = CI_ELSEWHERE_GROUPS,
                            own_jobs: dict[str, str] = CI_AUDIT_JOBS) -> list[str]:
    """THE PARTITION OF CI's AUDITS: `groups` and `own_jobs` partition the names of `audits` (each in exactly one group
    or one job of its own, none unknown). The `audits` job's `matrix.group` list is exactly the groups, and every step of
    it that runs a `python3 <script>` carries `matrix.group == '<g>'` in its `if` for a group `g` that holds that script's
    audit (or, for a script no audit names, `elsewhere_groups`' leg), so each audit runs in exactly the leg that owns it.
    An audit of `own_jobs` runs in its job (a step of it runs the audit's script) and in no step of the `audits` job."""
    from ci_workflow import jobs  # noqa: PLC0415 — this directory's: the one reader of a CI workflow's shape
    names = [n for n, _ in audits]
    placed = {n: sum(n in g for g in groups.values()) + (n in own_jobs) for n in names}
    bad = [f"audit {n} is in no AUDIT_GROUPS group and no CI_AUDIT_JOBS job" for n in names if not placed[n]]
    bad += [f"audit {n} is in more than one AUDIT_GROUPS group or CI_AUDIT_JOBS job" for n in names if placed[n] > 1]
    bad += [f"AUDIT_GROUPS names {n}, which is no audit" for g in groups.values() for n in g if n not in names]
    bad += [f"CI_AUDIT_JOBS names {n}, which is no audit" for n in own_jobs if n not in names]
    owner: dict[str, set[str]] = {}
    for group, members in groups.items():
        for name, cmd in audits:
            if name in members:
                owner.setdefault(cmd[0], set()).add(group)
    for script, group in elsewhere_groups.items():
        owner.setdefault(script, set()).add(group)
    by = {j.id: j for j in jobs(workflow)}
    own_script: dict[str, str] = {}
    for name, cmd in audits:
        if (jid := own_jobs.get(name)) is not None:
            own_script[cmd[0]] = jid
            if jid not in by:
                bad.append(f"CI_AUDIT_JOBS runs {name} in the job `{jid}`, which the workflow does not have")
            elif not _runs_script(by[jid].code_lines, cmd[0]):
                bad.append(f"CI's `{jid}` job runs no step of {cmd[0]}, the audit {name} CI_AUDIT_JOBS gives it")
    if "audits" not in by:
        return bad + ["the workflow has no `audits` job"]
    j = by["audits"]
    legs = list(j.matrix.get("group", ()))
    if sorted(legs) != sorted(groups):
        bad.append(f"CI's audits job runs the legs {legs}, AUDIT_GROUPS has {sorted(groups)}")
    for step in j.steps:
        for script in dict.fromkeys(m.group(1) for x in step.code_lines for m in CI_PYTHON_RE.finditer(x)):
            if script in own_script:
                bad.append(f"CI's audits job step `{step.label}` runs {script}, which CI_AUDIT_JOBS runs in its own job "
                           f"`{own_script[script]}`")
                continue
            owned = owner.get(script)
            if owned is None:
                continue  # not an audit: `ci_audits_not_in_gate` names it
            ran = set(CI_GROUP_RE.findall(step.value("if") or ""))
            if not ran or not ran <= owned:
                bad.append(f"CI's audits job step `{step.label}` runs {script} in the legs {sorted(ran) or 'all'}, "
                           f"AUDIT_GROUPS puts it in {sorted(owned)}")
    return bad


#: ⛔ EVERY GATE REUSES A SELF-TEST'S RECORDED PASS (generalized to the one gate by PB3022;
#: DESIGN-test-build-ci.md §3.14.10, §3.17.3): the gate's audits add this to SELF-TESTS, so a self-test whose inputs
#: are unchanged since a recorded PASS is REUSED, not run, and one that does run records its PASS for the next gate.
#: CI's self-test jobs, the Linux gate and a hand run never pass it: they run every self-test.
SELF_TESTS_REUSE = "--reuse"


#: The post-build half of the self-tests: the ones declaring `SELF-TEST-NEEDS: build` (scripts/self_tests.py), run only
#: when the change touches tooling (`TOOLING_ONLY`'s rule) by a gate that builds.
BUILT_SELF_TESTS = ["scripts/self_tests.py", "--built"]


#: ⛔ ONE SHAPE (owner Q1a, PB3022; DESIGN-test-build-ci.md §3.17.3): the gate takes no mode,
#: so no brief, skill, script, doc or test may tell anyone to run one: a caller left naming the deleted lander mode would
#: fail at the parameter binder, and one naming the implementer mode would teach a distinction that does not exist.
#: History (the DEVLOG, the kb/Work notes, frozen evidence) keeps its words. The `--audit-shape` audit (AUDITS' ONE SHAPE)
#: reads the tracked files of these trees and the root's Markdown files; it is not a compiler test, since a compiler
#: test that walked them all would make every script, skill and workflow a path a compiler test reads.
SHAPE_MODE_RE = re.compile(r"(?:-Mode|--mode)\s+(?:" + "implementer" + "|" + "lander" + r")\b")


SHAPE_TREES = (".claude/", ".github/", "scripts/", "docs/", "tests/")


SHAPE_EXTENSIONS = (".md", ".py", ".ps1", ".sh", ".js", ".cs", ".yml", ".json")


SHAPE_SKIPPED = ("bin", "obj", "TestResults", "claude-skills", "evidence", "Work", "worktrees")


def audit_shape(root: Path, paths: list[str]) -> list[str]:
    """ONE SHAPE's offenders among the tracked `paths` (`SHAPE_MODE_RE`): `path:line: text` for each line that names a
    gate mode, in the shape trees and the root's Markdown files, history and frozen evidence left out."""
    out: list[str] = []
    for rel in paths:
        parts = rel.split("/")
        in_tree = rel.startswith(SHAPE_TREES) and rel.endswith(SHAPE_EXTENSIONS)
        if not (in_tree and not any(p in SHAPE_SKIPPED for p in parts[:-1])) and not (len(parts) == 1 and rel.endswith(".md")):
            continue
        try:
            text = (root / rel).read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        out += [f"{rel}:{i}: {line.strip()}" for i, line in enumerate(text.splitlines(), 1) if SHAPE_MODE_RE.search(line)]
    return out


def audit_shape_main(root: Path = REPO) -> int:
    paths = subprocess.run(["git", "-C", str(root), "ls-files", "-z"], capture_output=True, check=True).stdout
    tracked = [p for p in paths.decode("utf-8").split("\0") if p]
    if ".claude/skills/workstream/templates/MANDATORY-PRACTICES.md" not in tracked:
        print("=== ONE SHAPE: NOT RUN — the tracked tree has no MANDATORY-PRACTICES.md: the walk is broken ===")
        return 2
    bad = audit_shape(root, tracked)
    for b in bad:
        print(f"    {b}")
    print("=== ONE SHAPE: " + (f"RED — {len(bad)} line(s) tell someone to run a gate mode; the gate has ONE shape, "
                                "`pwsh scripts/build-local.ps1 -Priority BelowNormal` (kb/Work PB3022) ===" if bad
                                else "GREEN — no live line names a gate mode ==="))
    return 1 if bad else 0
