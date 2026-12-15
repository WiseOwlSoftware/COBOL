#!/usr/bin/env python3
"""self_test_arms.py — ⛔ EVERY PIPELINE SELF-TEST STILL DECLARES THE ARMS ITS DESIGN REQUIRES (DESIGN-test-build-ci.md
section 3.14.4 arm (3)).

    python scripts/self_test_arms.py --self-test     # the planted arms, then every DECLARED script and the WIRING

A self-test quietly reduced to its happy path also exits 0, and a check that has never been seen to fail is not
evidence. So each script below must still DECLARE every arm named here: its source holds each string (adjacent string
literals joined first, so a label wrapped over two lines still counts). `EXACT` scripts declare exactly their arms, in
order, through `arm("<label>"` calls, and count them in their ALL GREEN line.

⛔ WHY HERE: a list of a script's arms held as a C# class in the compiler's test assembly, reading the script's text,
would make every change to one of these scripts a compiler change that only a build could check. The
lists are the pipeline's, and so is this check: it runs in the tooling lane, with the self-tests, and reads only the
scripts it names.

THE LOOP'S WIRING (`WIRING`): the same kind of fact about the code no self-test runs, the supervisor's starting of the
review lane and the enqueue unit's reading of it, held as patterns a
PowerShell function, a Markdown step or a whole file must and must not hold. The compiler's own generators and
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
EXACT = frozenset({"scripts/pipeline/capacity.py"})

#: ⛔ THE ARMS each script's self-test must declare.
DECLARED: dict[str, tuple[str, ...]] = {
    # kb/Work PB5218: the targets, their keys and the one store
    'scripts/buildgraph.py': (
        "a change to an input of one target only (the inventory) changes that target's key and not the other's",
        'a docs, kb or tooling-lane change leaves every key',
        'the store: a pass recorded at a key (worktree A) is up to date at that key for another reader (worktree B)',
        'a record that is not a pass is not up to date',
        'every worktree of a repository has the ONE store',
        "the store's directory is capacity's git common dir, the one reader of it",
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
        'case_06_red_self_test_said_at_once_stops_hosts_runner_runs_on',
        'case_07_a_runner_another_audit_stops_after_it_said_a_red_is_red',
        'case_27_audits_only_and_named_audits_say_a_red_self_test_at_once',
        'case_00_script_self_tests_audits_tooling_only_post',
        'case_04_gate_test_phase_writes_heartbeat_line_console',
        'case_03_change_inert_lane_kb_work_pb2878_runs',
        'case_04_red_audit_red_inert_lane_too_audits',
        'case_05_change_tooling_lane_kb_work_pb4395_runs',
        'case_06_red_audit_red_tooling_lane_audits_self',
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
        'case_05_the_hung_self_test_s_audit_turns_red_as_the_last_host_returns',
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
    'scripts/orchestrator/landing_measure.py': (
        'a record is a patch: later calls fill fields, the first enqueue time stays, and every stamp must follow the last',
        'an inconsistent record is refused: stamps out of order, an unknown cause, causes with no bounces, a bad number',
        "done is each carried change's earliest DONE report by its HEAD commit's time, never a report file's time: a finisher keeps its predecessor's, a train's changes come from its Report lines, nothing after the queue or already on main counts",
        'local gate seconds are the sum of every verdict.json in the worktree',
        'complete reads the merge time, counts only failed merge-group runs as bounces and takes the CI wall of the successful run',
        'summary sets the after column beside the before column, names unattributed bounces and says UNMEASURED for a figure it never saw',
        'freeze waits for a landing, refuses to rewrite the frozen copy, and the evidence figures are in the evidence file',
        "complete counts the pull request's own failed runs before the queue on its head branch (pre_queue_reds), and a branch with no pull-request run stays UNMEASURED, never 0",
        'a queue stall is recorded once per read with its cause and what the watch did, never as a bounce (complete re-reads the bounces and keeps the stalls), a malformed stall is refused, and summary counts the stalls',
        "the dispatch and review-clean stamps are read at enqueue from the dispatch ledger and the CLEAN verdict's findings record, a stamp out of order stays null, a re-enqueue after a bounce and a re-review is bounded by the record's first enqueue, for its DONE and its CLEAN alike (its record is never refused, kb/Work PB3710), and summary prints each stage and marks a span over the owner's bar",
        "the landing driver's steps are recorded start and end, a wait between two steps of one cycle above a minute is a DEFECT line and a wait between cycles is none, and summary prints them or says UNMEASURED",
    ),
    'scripts/orchestrator/group_sizes.py': (
        'an empty history keeps the turn cap',
        'an entry keeps the longest run seen and stays over-size once counted so',
        'a group a tick did not see running is finished, and a group still running is read by neither test',
        'a campaign whose latest groups all ran over is held to the notes its pace fits, at least one',
        'fewer than MIN_SAMPLES recorded groups say nothing',
        'one recent group that fitted keeps the turn cap',
        "the cap is the campaign's own limit over its pace",
        'an entry unseen for KEEP_DAYS is dropped',
    ),
    'scripts/orchestrator/progress.py': (
        'a DONE report whose implementer still gates is running, not a review stall',
        'a group still writing past its limit is OVER-SIZE, never a stall',
        'the running groups carry their campaigns, their limit and whether a tick counted them over-size',
        "a tick's running groups are recorded in the group-size history",
        'a started group or a DONE report with no act for',
        'each ledger group by its state, a group with no report and no act QUEUED, never running',
        'a group the rolling wave has not started (no report, no act) is queued: never a stall',
        'a gate in its test phase and a gate in the slot queue, each past',
        'a queued group of a wave that began and has shown no act for',
        'an orphaned dispatch is answered by a NOT STARTED report',
        'two reviewed groups, one of which drew FINDINGS at round 1',
        "the window's 100 minutes less 20 (a merged record) and 10 (an open one) in the queue",
        "a reviewer id's -rN suffix is its round",
        'each stalled item is posted once, never once per tick',
    ),
    'scripts/orchestrator/review_lane.py': (
        'a branch WAITING FOR REVIEW starts ONE reviewer, and no other state does',
        "the reviewer runs the role's own definition in a headless session, the prompt on stdin",
        'no agent starts under {what}',
        "no agent starts under a budget hold (the lane spends the loop's quota)",
        'a survey older than land_lane.SURVEY_MAX_AGE_MIN launches nothing',
        'a branch that moved since the survey is left for the next tick',
        'at most max-agents agents run at once, in survey order',
        "another reviewer's `start` at the head (no verdict, young) is a lease: no second reviewer",
        "the same `start` past the reviewer's deadline is a dead reviewer's: the lane reviews",
        'a verdict at the head in any findings file means reviewed: nothing starts',
        "kb/Work PB6580: a report written this minute is reviewed in this tick (no rolling wave reviews its own branch, "
        "so no other reviewer is coming)",
        "a verdict younger than STAMP_GRACE_MIN is left to its reviewer's own stamp",
        "a verdict in the lane's own file with no stamp in the report is stamped by the lane, not reviewed again",
        "another file's verdict at the head whose stamp never came is stamped by the lane (the branch would wait for ever)",
        'loop stops never make a HOLD for the enqueue unit',
        "the ENQUEUED attempt is NOT collected: its leads and landing record are still the unit's",
        "a tick that read a stale survey is not a tick: the lane still reports not ticking and the survey is the unit's to take",
        'a 15 min old survey is fresh to agent_work and to the tick alike',
        'a hold names the findings file a hand-dispatched reviewer records in, and `status` prints it (R1-5)',
        'the next tick mends the cut-off append and starts the SAME round again, with no hand repair',
        "the restart's prompt lists what the ended reviewer recorded and does not record it again",
        "a tear before more lines is the operator's: a HOLD, nothing started, the file untouched",
        "a mended torn-file hold with the unit's reviewer open in the lane's own file starts NO second reviewer",
        'once the unit has collected the hold, its reviewer gone, the lane starts the open round again',
        'a branch that moved past a reviewed head is round 2, a RE-REVIEW of the diff since that head',
        'after ATTEMPT_LIMIT reviewers with no verdict at one head the lane HOLDS, starts none, and asks for the unit',
        'an exit-4 stop and a DIRTY bounce each start a conflict finisher; a bounce for failed checks does not',
        'the lane collects the exit-4 attempt it started a finisher for',
        'ONE finisher per head: the same conflict at the same head starts none',
        'a finisher that ended with the head where it found it is a HOLD for the enqueue unit',
        'a conflict finisher its recovery PARKED at the head is a HOLD of kind conflict, and none starts again',
        'never ticked and a branch waits: the unit ticks it once',
        "a finisher in a worktree another holder leases is not started, naming the holder; one in a free worktree "
        "starts under a job lease its job record names",
        'the next tick asks again and says nothing new (once per holder), the waiting job taking no agent slot',
        'the hand lease released, the next tick starts it under a job lease of its own',
    ),
    'scripts/orchestrator/jobs.py': (
        'case_125_the_runner_ends_a_job_whose_exit_is_its_result_and_stops_its_agent_past_its_deadline_or_on_a_stop',
        'case_010_replay_a_conflict_finisher_dead_after_its_merge_of_main_is_resumed_at_it_within_one_tick',
        'case_020_replay_a_reviewer_dead_with_no_verdict_is_resumed_never_restarted_then_its_branch_held',
        'case_030_replay_a_review_ended_with_no_verdict_twice_at_one_head_is_held_from_the_jobs_alone',
        'case_040_replay_the_live_run_records_are_adopted_once_as_jobs_their_runners_kept',
        'case_050_replay_the_readers_answer_over_the_adopted_directory_as_over_the_run_records',
        # DESIGN-landing-pipeline.md sections 8.2 and 9.1: the job runner is the one holder of a job's lease, and an
        # operator's hold starts and resumes no job
        'case_010_every_role_has_one_answer_to_whether_its_job_takes_its_worktree_s_lease',
        'case_020_a_reviewer_s_job_takes_no_lease',
        'case_030_a_red_gate_s_finisher_and_a_decide_job_each_start_under_a_job_lease_their_prompt_names',
        'case_040_replay_a_worktree_a_hand_leases_starts_no_job_says_so_once_and_starts_it_once_released',
        'case_050_replay_a_dead_job_resumes_under_its_own_lease_with_no_take_over',
        'case_060_replay_a_job_s_own_stale_lease_is_taken_over_by_its_resume_and_the_health_line_names_the_job',
        'case_070_replay_another_holder_took_the_worktree_and_the_dead_job_waits_unparked_with_no_resume_counted',
        'case_080_the_runner_presents_its_lease_beats_it_and_gives_it_back_whatever_the_end',
        'case_090_replay_a_gate_beside_a_running_finisher_job_is_busy_and_a_landing_refused_while_its_own_gate_nests',
        'case_100_the_close_names_another_holder_s_live_lease_and_reads_a_busy_gate_as_no_verdict',
        'case_110_replay_a_dead_job_in_a_worktree_the_operator_holds_is_neither_resumed_nor_parked_until_the_hold_is_'
        'lifted',
        'case_120_the_close_reads_the_live_holder_under_a_dead_gate_s_layer',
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
    'scripts/pipeline/capacity.py': (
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
        "a self-test named in an entry point is found: a flag-handling one with its flag, a standalone one at all",
        "THE REAL TREE: no gate entry point runs one of the {len(tests)} discovered self-tests by hand",
        "ONE COUNT PER LEG: each CI job that deals the self-tests to shards states its count once",
        "a count the three places do not agree on is a finding, each way it can disagree",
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


#: ⛔ THE LOOP'S WIRING, which no self-test runs: (file, scope, the patterns the scope must hold, the patterns it must
#: not), each pattern a regular expression. A scope is `function <Name>` (a PowerShell function, to the next one), `step
#: <n>` (a Markdown unit's numbered step, to the next one) or "" (the whole file); a scope the file lacks is a
#: finding (DESIGN-orchestrator-loop.md section 4.9.1): the loop's review lane reviews and finishes BESIDE the landing lane, both
#: run by the landing driver (its `review` step right after its `land` step, on the survey that step
#: wrote), which the supervisor starts with `landing_driver.py ensure` as a BACKGROUND process from `Start-DriverCall`,
#: passing the launch of -ClaudeExe and -ReviewAgents, and never waits for (the event loop reads the unit's stream,
#: ticks the startup watchdog and checks STOP; the call names the supervisor, whose settings `ensure` records for its
#: own account lane; `-ReviewAgents 0` gives that lane no review step; and
#: the enqueue unit's step 2 reads the lane and starts no reviewer (two reviewers would race for one branch). The lane's
#: own decisions are review_lane.py's self-test's (DECLARED above); the driver's are test_landing_driver.py's.
WIRING: tuple[tuple[str, str, tuple[str, ...], tuple[str, ...]], ...] = (
    ("scripts/orchestrator/orchestrate.ps1", "function Start-DriverCall",
     (r"'landing_driver\.py'", r"'ensure'", r"Resolve-Launch \$ClaudeExe", r"Start-PyBackground", r"'--max-agents', \"\$ReviewAgents\"",
      r"'--supervisor-pid', \"\$PID\""),
     (r"WaitForExit",)),
    ("scripts/orchestrator/orchestrate.ps1", "function Step-Lane", (r"\bComplete-DriverCall\b", r"\bStart-DriverCall\b"), ()),
    ("scripts/orchestrator/landing_driver.py", "", (r"\"review\": s\.max_agents > 0",), ()),
    ("scripts/orchestrator/orchestrate.ps1", "", (r"\[int\]\$ReviewAgents\s*=\s*[1-9]\d*",), ()),
    ("scripts/orchestrator/units/enqueue.md", "step 2",
     (r"review_lane\.py status", r"review_lane\.py tick", r"review_lane\.py collect"), ()),
    # Step 4 registers a finisher's job under an id that names its brief, then writes the brief, then starts the job: a
    # session that dies between the steps leaves a job the lanes read, never a brief no job owns (DESIGN-landing-pipeline.md
    # section 8.1).
    ("scripts/orchestrator/units/enqueue.md", "step 4",
     (r"(?s)jobs\.py\s+register\s+--id\s+<id>\s.*\bThen\s+write\s+the\s+brief\b.*\bjobs\.py\s+start\s+<id>",), ()),
    # The retired wording: step 2 dispatched a reviewer for EVERY WAITING FOR REVIEW row.
    ("scripts/orchestrator/units/enqueue.md", "", (), (r"REVIEW FIRST",)),
)


def scope_of(text: str, scope: str) -> str | None:
    """The text of `scope` in `text` (see WIRING), or None when the file has no such scope."""
    if not scope:
        return text
    kind, _, name = scope.partition(" ")
    if kind == "function":
        m = re.search(rf"^function {re.escape(name)}\b.*?(?=^function |\Z)", text, re.MULTILINE | re.DOTALL)
    elif kind == "step":
        m = re.search(rf"^{re.escape(name)}\. .*?(?=^\d+[a-z]?\. |\Z)", text, re.MULTILINE | re.DOTALL)
    else:
        raise ValueError(f"no such scope kind: {scope!r}")
    return m.group(0) if m else None


def wiring_findings(root: Path = REPO, wiring=WIRING) -> list[str]:
    """Every file of `wiring` that is missing, every scope it lacks, every pattern its scope lacks and
    every one it holds that it must not."""
    bad: list[str] = []
    for rel, scope, holds, lacks in wiring:
        path = root / rel
        if not path.is_file():
            bad.append(f"{rel}: missing")
            continue
        text = scope_of(path.read_text(encoding="utf-8").replace("\r\n", "\n"), scope)
        where = f"{rel} ({scope})" if scope else rel
        if text is None:
            bad.append(f"{where}: no such scope")
            continue
        bad += [f"{where}: no longer holds /{p}/" for p in holds if not re.search(p, text)]
        bad += [f"{where}: holds /{p}/, which it must not" for p in lacks if re.search(p, text)]
    return bad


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
            # a CONVERTED subject (DESIGN-orchestrator-loop.md section 16.2): each arm is the name of a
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
        (root / "s.ps1").write_text("function Start-It {\n    Start-PyBackground 'x.py' 'tick'\n    $p.WaitForExit()\n}\n"
                                    "function Next {\n    Start-It\n}\n", encoding="utf-8", newline="\n")
        (root / "u.md").write_text("1. one\n2. read `x.py status`\n   then go\n3. three REVIEW FIRST\n", encoding="utf-8",
                                   newline="\n")
        planted = (("s.ps1", "function Start-It", (r"Start-PyBackground", r"'tick'", r"'other'"), (r"WaitForExit",)),
                   ("s.ps1", "function Next", (r"\bStart-It\b",), ()), ("s.ps1", "function Gone", (), ()),
                   ("u.md", "step 2", (r"x\.py status", r"then go"), (r"REVIEW FIRST",)),
                   ("u.md", "", (), (r"REVIEW FIRST",)), ("gone.md", "", (), ()))
        expect("wiring: a pattern a scope no longer holds, one it must not hold, a scope the file no longer has and a "
               "missing file are named; a function ends at the next, a step at the next step",
               wiring_findings(root, planted),
               ["s.ps1 (function Start-It): no longer holds /'other'/",
                "s.ps1 (function Start-It): holds /WaitForExit/, which it must not",
                "s.ps1 (function Gone): no such scope",
                "u.md: holds /REVIEW FIRST/, which it must not", "gone.md: missing"])
    expect("THE REAL TREE: every script still declares every arm its design requires", findings(), [])
    expect("THE REAL TREE: the supervisor ensures the landing driver in the background, whose review step follows its "
           "landing step, and the enqueue unit's step 2 reads the lane and starts no reviewer (kb/Work PB3608, PB6580)",
           wiring_findings(), [])
    print(f"=== SELF-TEST ARMS SELF-TEST: {'FAIL — ' + str(len(failures)) if failures else 'PASS'} "
          f"({len(DECLARED)} scripts) ===")
    return 1 if failures else 0


if __name__ == "__main__":
    ensure_utf8()
    if sys.argv[1:] == ["--self-test"]:
        sys.exit(self_test())
    print(__doc__.splitlines()[0])
    sys.exit(2)
