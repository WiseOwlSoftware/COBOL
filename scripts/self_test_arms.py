#!/usr/bin/env python3
"""self_test_arms.py — ⛔ EVERY PIPELINE SELF-TEST STILL DECLARES THE ARMS ITS DESIGN REQUIRES (DESIGN-test-build-ci.md
section 3.14.4 arm (3)).

    python scripts/self_test_arms.py --self-test     # the planted arms, then every DECLARED script

A self-test quietly reduced to its happy path also exits 0, and a check that has never been seen to fail is not
evidence. So each script below must still DECLARE every arm named here: its source holds each string (adjacent string
literals joined first, so a label wrapped over two lines still counts). `EXACT` scripts declare exactly their arms, in
order, through `arm("<label>"` calls, and count them in their ALL GREEN line.

⛔ WHY HERE: a list of a script's arms held as a C# class in the compiler's test assembly, reading the script's text,
would make every change to one of these scripts a compiler change that only a build could check. The
lists are the pipeline's, and so is this check: it runs in the tooling lane, with the self-tests, and reads only the
scripts it names.

The compiler's own generators and
extractors (scripts/arch/census.py, scripts/spec/derive_verdict_batch.py) keep their C# lists: a compiler test checks
their output.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import selftest_layout  # noqa: E402  (this directory's: where a converted subject's cases live)
from standard_streams import ensure_utf8  # noqa: E402

REPO = Path(__file__).resolve().parents[1]

#: Adjacent string literals (`"a "` then `"b"` on the next line, an f-string included): joined before a search.
ADJACENT_LITERALS = re.compile(r"""["']\s*\n\s*f?["']""")
#: An EXACT script's arm call, and its ALL GREEN count.
ARM_CALL = re.compile(r"""^\s*arm\((?:"(?P<d>[^"]+)"|'(?P<s>[^']+)')""", re.MULTILINE)
ALL_GREEN = re.compile(r"ALL GREEN — (?P<n>\d+) arms")

#: The scripts whose self-test must declare exactly their arms, in order (the gate cap's FIFO arms).
EXACT = frozenset({"scripts/gate_slot.py"})

#: ⛔ THE ARMS each script's self-test must declare.
DECLARED: dict[str, tuple[str, ...]] = {
    # kb/Work PB5218: the targets, their keys and the one store
    'scripts/buildgraph.py': (
        "a change to an input of one target only (the inventory) changes that target's key and not the other's",
        'a docs, kb or tooling-lane change leaves every key',
        'the store: a pass recorded at a key (worktree A) is up to date at that key for another reader (worktree B)',
        'a record that is not a pass is not up to date',
        'every worktree of a repository has the ONE store',
        "the store's directory is gate_slot's git common dir, the one reader of it",
        'the BUILD TARGETS audit: sources whose reads lie in the declared inputs are clean',
        # kb/Work PB5235: the store's transport, the ref
        "the transport: a pass published from the host's store is read back from the remote ref by a partial clone",
        "a record read from the ref is held to the store's one rule",
        "two publishers' records are a union on the ref (neither loses the other's)",
        'a publisher that loses its lease to another mid-publish re-reads and re-sends',
        'the real targets file loads',
        # kb/Work PB5231: generated targets, their output digests and the dependencies keyed on them
        "a generated target's first run is traced and recorded",
        "an inventory edit that leaves the generator's output unchanged re-runs the generator (its key changed) and",
        "an inventory edit that changes the generator's output changes the dependent's key",
        'a generator source edit re-runs the generator',
        'outputs on disk that are not the recorded ones are generated again',
        'a second worktree at another path generates the same output digest',
        'a dependency cycle is refused, naming it',
        'a missing dependency record is not up to date',
        'a nondeterministic output (planted: the time) is refused',
        'a traced generation that opens a tracked path outside its inputs is refused',
        'an output the target does not declare is refused',
        # kb/Work PB5231 review round 1
        'an undeclared import that is already cached is refused by the trace',
        'the static check refuses an existence probe of a path outside the inputs',
        "the generator's program is reached through the dependency only at its ONE hand-off site",
        'a module loaded by spec_from_file_location + exec_module (never in sys.modules), with a warm cache',
    ),
    # kb/Work PB5235: the merge group's plan over the store ref, and the workflow held to it
    'scripts/ci_plan.py': (
        "the Windows leg keys Conformance on the generator's output digest the ref records at the generator's key",
        "a change to the GENERATOR's inputs (inv/) moves its key off its record",
        'a record is accepted only at the key CI computes',
        "a pass whose facets are not the leg's, and a record filed under a key it does not name, are refused",
        '--no-records reads no ref and runs every test target',
        # kb/Work PB5235 round 2: a leg's generated targets, made once and handed to its shards
        "`generate` makes the plan's generated targets once, traced",
        'a generation that does not reproduce the digest the plan keyed on is a named Nondeterministic red',
        '`handed`: a shard whose hosts ran the handed suite is GREEN',
        "`list` lists each assembly of the plan's set from its target's project, handing a dependent target's",
        'the store ref is read loudly',
        'the real workflow runs each leg as CI_LEGS states it',
        'the wiring check names a Windows Unit step that runs whatever the plan says',
        "a Windows Conformance step not handed the leg's generated suite",
    ),
    'scripts/gate.py': (
        'case_00_whole_planted_population_green_every_assembly_exact',
        'case_02_dropped_case_never_ran_gate_red',
        'case_03_case_run_twice_ran_twice_gate_red',
        'case_04_trx_definition_listing_never_printed_not_population',
        'case_05_skipped_case_counted_skipped_never_ran_gate',
        'case_06_host_wrote_trx_unmeasured_gate_red',
        'case_07_red_host_makes_gate_red_exit_1',
        'case_00_re_gate_hands_every_host_classes_red',
        'case_01_population_cannot_be_listed_not_run_population',
        'case_02_red_audit_tracked_rendered_view_known_before',
        'case_03_audit_turns_red_while_gate_queues_slot',
        'case_05_audit_red_only_after_test_hosts_have',
        'case_00_every_code_lane_runs_the_same_audits_and_records_its_tooling_flag',
        'case_04_gate_test_phase_writes_heartbeat_line_console',
        'case_03_change_inert_lane_kb_work_pb2878_runs',
        'case_04_red_audit_red_inert_lane_too_audits',
        'case_05_change_tooling_lane_kb_work_pb4395_runs',
        'case_06_red_audit_red_tooling_lane_too',
        'case_00_shared_gate_settings_turn_malformed_while_gate',
        'case_01_defect_work_beside_critical_path_named_red',
        'case_02_one_shape_kb_work_pb3022_every_gate',
        'case_00_second_gate_same_worktree_refused_at_once',
        'case_10_the_one_verdict_reader_and_every_not_run_cause',
        'case_20_the_lock_per_worktree_the_bounce_fetch_and_the_measured_tree',
        'case_30_run_numbers_live_gates_and_the_reuse_of_a_recorded_green',
        'case_40_the_record_the_gate_writes',
        'case_10_what_a_regate_never_reuses',
        'case_20_a_retry_runs_only_the_red_run_s_cases',
        'case_30_a_composition_across_inert_commits',
        'case_40_a_stopped_run_is_recovered_from_its_own_files',
        'case_05_an_audit_red_past_the_last_host_turns_red_as_the_last_host_returns',
        'case_10_each_target_is_up_to_date_at_its_own_key',
        'case_20_the_real_keys',
        'case_30_the_generated_target',
        'case_40_a_cycle_in_the_targets_file_is_refused',
        'case_03_defect_driver_still_ends_one_verdict_line',
        'case_00_await_reads_verdict_file_line_exit_code',
    ),
    'scripts/test_population.py': (
        'short: a dropped case is NEVER RAN',
        'over: a case twice is RAN TWICE',
        'shard overlap that KEEPS THE COUNT',
        'skipped: a NotExecuted-only definition is counted skipped',
        'definitions, not result names',
        'passed_cases keeps a definition with a Passed result',
        'a retry composes with the passes it carried',
        'a case neither carried nor run again is still NEVER RAN',
        'a definition the listing never printed is NOT IN THE POPULATION',
        'stopped early',
        'two listings that disagree are an ERROR',
        'an EMPTY population is an ERROR',
        '`scrubbed <command>` runs the command without a planted gate variable',
        'red_classes: the class of every definition with a Failed result',
        'the XML range is stated once, as escapes',
        'audit-callers flags every unscrubbed shape',
        "a generated target's hand-off variable is set only beside",
        'failure_cause: two collections that differ at their first element',
        'the items an Assert.All lists, the first alone',
        'failure_cause: an Assert.All that fails on every item',
        'failure_cause: a header that stands alone names no cause',
    ),
    'scripts/test_leg_report.py': (
        'calibration: the retired build-local.ps1 filter DROPS the planted message',
        'calibration: the retired build-local.sh filter DROPS the planted message',
        'fires MESSAGE',
        'fires STACK',
        'fires WHOLE',
        'fires NO-VERDICT',
        'fires CLI',
        'fires UNREADABLE',
        'silent on GREEN',
        'silent CLI',
    ),
    'scripts/arch/perf_baseline.py': (
        'silent on identical records',
        'silent within the band',
        'fires REGRESSION',
        'fires ALLOC',
        'fires PEAK',
        'fires MISSING',
        'flags CONDITIONS',
        'round-trips the record',
        'programs agree',
        "peak sees a child's own",
        'reads the record scripts/gate.py writes',
        'refuses a RED gate',
        'refuses a gate run that REUSED',
        'refuses a gate of the inert lane',
        'refuses a record of another schema',
    ),
    'scripts/test_held_analyzer_output.py': (
        'the generator project builds from a scratch copy',
        'premise: a process that loaded the output holds it (it cannot be opened for writing)',
        'a rebuild with a fresh output succeeds while the old output is held',
        'a rebuild with nothing new leaves bin as it was',
        'once the holder is gone the next fresh output deletes the held copy and leaves none',
    ),
    'scripts/git_batch.py': (
        'resolve: each name as `rev-parse --verify -q <name>^{commit}` answers it (None for a non-commit)',
        'Ancestry: parents and tree as `rev-list --parents` / `<c>^{tree}` read them',
        'Ancestry.is_ancestor is `merge-base --is-ancestor` (from memory beyond the base, from git on it)',
        "Ancestry: a tip that names no commit raises (never 'on the base')",
        'Ancestry: a missing base excludes nothing (every commit the tip reaches)',
        'Ancestry.of: a known parent map, no git',
        "Ancestry.on_base_line: `rev-list --first-parent <base>` holds it; a merged branch's own commit is off it",
        'Ancestry.on_base_line: a missing base, or a graph with no repository, holds nothing',
        'diff_names: one block per pair, empty diffs included, as `git diff --name-only` per pair',
        "diff_patches: each pair's -U0 patch of the pathspec, as `git diff -U0` per pair",
        "object_ids: each `<rev>:<path>` as `rev-parse -q --verify` answers it ('' when absent)",
        'tree_entries: each `<rev>:<dir>` as `ls-tree` lists its files (subdirectories left out; None for no such directory)',
        'blobs: each distinct object id as `cat-file blob` reads it, once however often it is asked',
        'blobs: an id that names no blob raises',
        'patch_ids: each commit as `git show | git patch-id --stable` gives it, a root commit included, merges absent',
        'patch_ids: a cherry-pick of a commit shares its id (the key `git cherry` matches on)',
    ),
    'scripts/gate_slot.py': (
        'FIFO order: a later waiter never overtakes a live earlier ticket, a re-gate queues last',
        "the exclusive stage's widen gives its slot back while it waits, holds every slot, then narrows to one",
        'a killed holder releases its slot',
        'a dead waiter leaves the queue',
        'an orphaned tree is killed (Windows) or keeps its slot until it exits (Linux)',
        "the common dir is read from the checkout's pointer files, a Windows drive path as the WSL mount on Linux (kb/Work PB6845)",
        'the slots are shared across worktrees',
        'one shared cap: a raise from another worktree reaches the queued gates at once, no head-of-line block',
        'an expired setting is the default again; a malformed file stops the gate; bad values are refused',
        'status shows every held slot, one above the cap in force included',
        'the coded default, with no setting: cap 2 (two gates at once, a third queues), and no scope or light pool',
        'clear returns the cap to its coded default, and repairs a malformed file',
        'gate classes in service order: landing, then fix, then implementer tickets, FIFO within each class',
        "a hold far past the median of its kind's recorded holds is flagged by status, never killed",
        'a queued waiter whose abandon turns true withdraws its ticket at once and never takes the slot (kb/Work PB5322)',
        'a first ticket with a slot free waits for COMMIT while the admission refuses, then takes it (kb/Work PB5697)',
        'a waiting gate says why a later ticket is served first (fix before implementer) and what the gate next in line waits for',
        'a queued gate whose place does not move still writes a heartbeat line at every interval (kb/Work PB5097)',
        'the host-wide child budget: threads and processes hold at most the cap, waits are ledgered, a killed holder frees its slot (kb/Work PB6807)',
    ),
    'scripts/spec/audit_code_citations.py': (
        '("SUBJECT",', '("HEADER",', '("PHANTOM",', '("FORMAT-NAME",', '("FORMAT-RULE",',
        # the ordinal arms RESOLVE retired (RULE, SUBITEM, FORMAT, QUOTE-RULE) keep their legs, now RESOLVE's
        '("no-format", "/// PERFORM VARYING', '("no-sub-item", "/// serial SEARCH',
        '("no-ordinal", "// the receiver rules (§2023:14.9.25.4 GR6/GR99)',  # citation-audit: example
        # RESOLVE: every citation of every edition through cite.resolve, and its shrink-only baseline
        '("no-ordinal", "the SORT statement (§1985:XI.4.4.4 GR99)")', '("no-rule-list", "COMPUTE (§2023:14.9.8 GR1)")',  # citation-audit: example
        'the baseline allows its entries wherever their line moves',
        'the baseline reader refuses an entry carrying a key no entry has',
        '("CITATION",', 'BARE fires on a bare 2023 citation',  # the edition form and its phase-2 refusal
        '("DIAG-NO-RULE",', '("DIAG-UNQUALIFIED",',  # the DIAGNOSTIC-STRING family
        # CONSTRUCT-CODE: a construct citation names the ISO rule only. One arm per kind of token it refuses.
        '("a C# member",', '("a source file",', '("a call",', '("a generated name",', '("a PascalCase identifier",',
        '("a camelCase identifier",', '("a SCREAMING_SNAKE identifier",', '("a generic type",',
        '("a leading-underscore identifier",', '("an implementation-status word",', '("a DEVLOG / register pointer",',
        '("a phase / wave / step marker",', '("an emit-site or gate pointer",', '("a decision or review id",',
        '("a line pointer into the spec",',
        'silent on the REPAIRED', 'silent calibration',
        # the designator form: an unread designator is refused, glued where it has one form
        '("designator-not-canonical", "// the receiver (§2023:14.9.25.4 rule 6)',  # citation-audit: example
        'is not read for the designator form',
    ),
    'scripts/spec/audit_doc_citations.py': (
        '("prefix, misfiled", "misfiled"', '("postfix, misfiled", "misfiled"', '("elided quotation", "elided"',
        '("elided quotation, repaired", None', '("paraphrase, not an elision", "absent"',
        'fires   on a file WITHOUT', 'silent  on the same file WITH it',
        'in-process: every ruling made with no process spawned',
        '("1985, misfiled", "misfiled"',  # a 1985 citation checked against the 1985 transcription
        'PAIRS fires on a register',
    ),
    'scripts/spec/cite.py': (
        'fires EMPTY-NEEDLE (check)', 'fires EMPTY-NEEDLE (find)', 'pins 14.7.7 2) bare', 'pins 14.9.8.4 1) b)',
        'accepts the PRINTED form (C6)', 'fires on a wrong clause',
        'reads the transcription of the edition the citation names (2002)', 'an edition whose transcription is absent exits naming it',
        'fires on a 1985 paragraph of the wrong section',
        # every part of a citation, in every edition, and the catalog's boundaries anchored
        '1985: GR99 fails', '1985: a real quotation under the wrong ordinal (GR10) fails', '1985: the right ordinal passes',
        '1985: a one-character quotation fails', '1985: a paragraph with no general rules cited GR1 fails',
        '1985: a sub-item', '2023: GR99 fails', '2023: a real quotation under the wrong ordinal fails',
        '2023: the wrong sub-item fails', '2023: a one-character quotation fails', '2023: a clause with no syntax rules',
        '2023: a designator form the checker does not read fails by name', '2002 catalog mode: GR99 fails',
        '2002 catalog mode: a real quotation under the wrong ordinal fails', '2002 catalog mode: a one-character',
        '2002 catalog mode: a clause with no general rules', '2002 catalog mode: a catalog row the transcription does not carry',
        '2002: GR99 fails', '2002: the wrong ordinal fails', '2014 LABEL MODE: GR6c',
        'every row of every held catalog is anchored',
        # one designator grammar; --find reads the amendments
        'every designator the suggester can print parses', 'a sub-item of a restarted list is suggested',
        '--find --edition 1985 searches the amendments',
    ),
    # THE ONE CITATION PARSER every edition, every locator shape and each rejection.
    'scripts/spec/citation.py': (
        'rejects an unknown edition', 'rejects a 1985 locator without its section', 'rejects a Roman locator for 2023',
        'refuses a bare citation, naming the edition form it lacks', '2023 phantom refused',
        '1985 paragraph outside its section is refused', '1985 printed page validates', '1985 appendix paragraph validates',
        '2002 validates against its transcription once it exists', 'scan flags an unknown edition',
        'the 1985 universe ends at the first amendment',
    ),
    # THE RUNNER: the planted-tree arms are the "a failing self-test turns the gate red" proof,
    # the fleet arms the reuse, the machine-wide budget and the hang detector; the real-tree arms the net and the entry
    # points (until, SelfTestDiscoveryDriftTests). The `({planted})` arm runs once per planted unreadable
    # script, so both stay planted.
    'scripts/self_tests.py': tuple("arm: " + a for a in (
        "a script that only PASSES --self-test to another is not",
        "a docstring or comment mention is not",
        "a bash `--self-test)` case arm is a self-test",
        "test_*.ps1 is a standalone self-test",
        "a windows-only self-test does not run on linux",
        "a marker SHOWN past the header (a docstring example) declares nothing",
        "--built runs exactly the build-needing ones, the default run the rest",
        "discovery finds the planted tree's three self-tests",
        "a tracked script discovery cannot read ({planted}) fails discovery, never drops out",
        "each self-test gets a private COBOL_COORD_DIR",
        "each self-test commits under the private global config's identity, never the caller's",
        "a failing self-test is RED",
        "a failing self-test's output reaches the console",
        "a self-test for another platform is NOT RUN, not run",
        "one red makes the verdict RED",
        "the verdict names the red and the not-run one with its reason",
        "a full run (CI, the Linux gate, a hand run) runs every self-test and records each PASS",
        "the recorded PASS holds a file read through a name built at run time (the trace saw it)",
        "a malformed record in the store is skipped, never a crash of the gate, and the good PASS still found",
        "{_FLEET_GATES} concurrent gates on an unchanged tree re-run nothing (every one REUSED)",
        "a changed input re-runs exactly the self-test that read it (each run a real one); the others are REUSED in "
        "every gate",
        "{_FLEET_GATES} gates running the same self-test at once run at most the budget's {_FLEET_CAP} at a time, and "
        "none hangs",
        "an edited import re-runs the self-test that imports it, and only that one",
        "a self-test still running past the hang detector is HANG — its own state, verdict and exit code, never RED",
        "a hung self-test is never said in THE RED FILE: a HANG is no red",
        "THE RED FILE says a red self-test the moment it ends, while the run goes on: the slower one read the line "
        "before it ended",
        "THE RED FILE holds one whole line per red self-test, in the order they ended, each with its path and its first "
        "failing line",
        "a run with no red self-test writes nothing to THE RED FILE",
        "a red file that cannot be written is said on the console, and the run and its verdict go on",
        "the reader takes only whole lines, each once",
        "a red's first failing line is its first FAIL or ⛔ line, else its first traceback's exception line, else none",
        "a red the runner finds after the self-test passed is said in THE RED FILE too, by the runner's ⛔ line",
        "a Python self-test whose trace does not show its own file records no PASS (the tracer did not run)",
        "the net finds a flag beside argv, a test_* name and a shell case arm, never a comment or a list that only "
        "passes the flag",
        "THE REAL TREE: every self-test the net finds is discovered by the runner",
    )) + ('("broken.py", ', '("latin1.py", '),
    # THE SCRATCH-REPOSITORY FIXTURE: an arm for each guarantee and each audit arm.
    'scripts/scratch_repo.py': (
        "isolation: a caller's GIT_DIR never reaches a fixture command",
        "isolate() drops git's repository-selection variables from this process",
        "settings: the identity, no automatic maintenance and no signing are the repository's own config",
        "checking: a failing fixture command raises, naming the command and the directory",
        "run: the unchecked form returns git's exit code",
        "origin: a bare repository with the fixture's settings, added as the remote, receives a push",
        "clone: a second clone of the origin, with the fixture's settings",
        "worktree: a linked worktree on its own branch, its commit dated by `when`",
        "options: given to every command of the object that holds them",
        "audit SPAWN: a git argv in a self-test function",
        "audit INIT: an `init` argv list and an `init` helper call in a self-test",
        "audit HELPER: a self-test's nested helper over the module's own git function",
        "audit INIT: a top-level function only self-test code reaches is read by the INIT arm",
        "audit: the code under test's git, and a self-test CALLING it, are no finding",
        "audit EMPTY: a tree with no self-test code is RED, never a green over nothing",
        "audit SCRATCH: a self-test's tempfile.mkdtemp and rmtree(ignore_errors=True) are findings",
        "remove_tree: a read-only file (git writes its objects so) goes with its directory",
        "scratch_dir: its directory, read-only entries included, is removed when the process ends by",
        "the tree: no self-test drives git around the fixture",
        "rules once: a hand-made repository (never a comment), a second --local-env-vars reading, a second identity, a "
        "scrub away from its home and a runner that no longer imports the settings are each named",
        "THE REAL TREE: no script but the fixture creates a repository",
    ),
}


def joined(source: str) -> str:
    return ADJACENT_LITERALS.sub("", source.replace("\r\n", "\n"))


def findings(root: Path = REPO, declared: dict[str, tuple[str, ...]] = DECLARED,
             exact: frozenset[str] = EXACT) -> list[str]:
    """Every script that is missing, every arm a script does not declare, and an EXACT script whose arm calls are not
    its list in order or whose ALL GREEN count is not their number."""
    bad: list[str] = []
    for rel, arms in declared.items():
        path = root / rel
        if not path.is_file():
            bad.append(f"{rel}: the self-test's script is missing")
            continue
        tests = selftest_layout.tests_dir_of(rel)
        if tests is not None and (root / tests).is_dir():
            # a CONVERTED subject: each arm is the name of a
            # `case_` function of its tests directory, and a deleted case is a finding as a deleted arm is
            cases = "\n".join(p.read_text(encoding="utf-8") for p in sorted((root / tests).glob("test_*.py")))
            bad += [f"{rel}: its tests directory {tests} no longer defines the case {a!r} (a deleted case still exits 0)"
                    for a in arms if not re.search(rf"^def {re.escape(a)}\(", cases, re.MULTILINE)]
            continue
        source = path.read_text(encoding="utf-8")
        text = joined(source)
        bad += [f"{rel}: `--self-test` no longer declares the arm {a!r} (a deleted arm still exits 0)"
                for a in arms if a not in text]
        if rel in exact:
            calls = [m.group("d") or m.group("s") for m in ARM_CALL.finditer(source)]
            if calls != list(arms):
                bad.append(f"{rel}: its arm calls are not exactly the declared arms, in order: {calls}")
            total = ALL_GREEN.search(source)
            if not total or int(total.group("n")) != len(calls):
                bad.append(f"{rel}: its `ALL GREEN — <n> arms` line does not count its {len(calls)} arm(s)")
    return bad


def self_test() -> int:
    failures: list[str] = []

    def expect(label: str, got, want) -> None:
        ok = got == want
        print(f"  {'ok  ' if ok else 'FAIL'} {label}" + ("" if ok else f": got {got!r}, want {want!r}"))
        if not ok:
            failures.append(label)

    import tempfile  # noqa: PLC0415

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        (root / "a.py").write_text('arm("one fires")\nprint("two is "\n      f"wrapped")\n', encoding="utf-8",
                                   newline="\n")
        (root / "x.py").write_text('arm("first")\narm("second")\nprint("ALL GREEN — 2 arms")\n', encoding="utf-8",
                                   newline="\n")
        expect("a declared arm, one wrapped over two literals included, is found; a missing one and a missing script "
               "are named",
               findings(root, {"a.py": ("one fires", "two is wrapped", "three"), "gone.py": ("x",)}, frozenset()),
               ["a.py: `--self-test` no longer declares the arm 'three' (a deleted arm still exits 0)",
                "gone.py: the self-test's script is missing"])
        expect("an EXACT script must call exactly its arms in order and count them",
               (findings(root, {"x.py": ("first", "second")}, frozenset({"x.py"})),
                len(findings(root, {"x.py": ("second", "first")}, frozenset({"x.py"})))), ([], 1))
        (root / "scripts" / "selftests" / "c").mkdir(parents=True)
        (root / "scripts" / "c.py").write_text("X = 1\n", encoding="utf-8", newline="\n")
        (root / "scripts" / "selftests" / "c" / "test_w.py").write_text(
            "def case_one(expect):\n    expect('a', True)\n\ndef case_two(expect):\n    expect('b', True)\n",
            encoding="utf-8", newline="\n")
        expect("a CONVERTED subject's arms are case names of its tests directory: a case it no longer defines is "
               "named, the script's own text is not read (kb/Work PB5428)",
               findings(root, {"scripts/c.py": ("case_one", "case_two", "case_three")}, frozenset()),
               ["scripts/c.py: its tests directory scripts/selftests/c no longer defines the case 'case_three' "
                "(a deleted case still exits 0)"])
    expect("THE REAL TREE: every script still declares every arm its design requires", findings(), [])
    print(f"=== SELF-TEST ARMS SELF-TEST: {'FAIL — ' + str(len(failures)) if failures else 'PASS'} "
          f"({len(DECLARED)} scripts) ===")
    return 1 if failures else 0


if __name__ == "__main__":
    ensure_utf8()
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(self_test())
    print(__doc__.splitlines()[0])
    sys.exit(2)
