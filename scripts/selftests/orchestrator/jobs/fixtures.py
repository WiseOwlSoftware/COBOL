#!/usr/bin/env python3
"""The recorded incidents the jobs and landing-states cases replay (DESIGN-landing-pipeline.md sections 8 and 9.2):
each is what the lane's records and the operator's mail showed, keyed by name, the facts a case plants. No case lives
here; the data lives outside scripts/orchestrator, whose cited note ids only go down (id_ratchet.py). `REVIEW_LANE`
holds the review lane's runs the replays of its agents as jobs plant (test_review_lane_jobs.py)."""
from __future__ import annotations

INCIDENTS: dict[str, dict] = {'bounce-while-stopped-20261213': {'why': 'Pull request #2746 (train-20261213T002418Z) was removed from the merge '
                                          'queue twice, at 02:29Z and 02:47Z on 2026-12-13, while the loop was '
                                          'stopped, and nothing said so until it was found by hand. The driver '
                                          'observes while the loop is stopped (section 9.2): every cycle it ticks '
                                          'the landing lane in OBSERVE, which journals each removal GitHub reports '
                                          "as `bounced` in the branch's landing journal and starts nothing; "
                                          'lane_health prints the open bounce with its age.',
                                   'recorded': 'landing-measurements.jsonl pr 2746 (two INFRA bounces); '
                                               'kb/Work/PB7081.md',
                                   'branch': 'train-20261213T002418Z',
                                   'pr': 2746,
                                   'head': 'e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1',
                                   'reads': [{'at': '2026-12-13T02:31:00+00:00',
                                              'removed': 'FAILED_CHECKS at 2026-12-13T02:29:10Z',
                                              'in_queue': False},
                                             {'at': '2026-12-13T02:36:00+00:00',
                                              'removed': 'FAILED_CHECKS at 2026-12-13T02:29:10Z',
                                              'in_queue': True},
                                             {'at': '2026-12-13T02:49:00+00:00',
                                              'removed': 'FAILED_CHECKS at 2026-12-13T02:47:40Z',
                                              'in_queue': False},
                                             {'at': '2026-12-13T02:54:00+00:00',
                                              'removed': 'FAILED_CHECKS at 2026-12-13T02:47:40Z',
                                              'in_queue': False}],
                                   'expect': {'events': ['bounced', 'cleared', 'bounced'],
                                              'open_at_end': 1,
                                              'started': 0}},
 'decision-class-20261212': {'why': "Account 2's two DECISION-class defects and the abandon of a8a2e744f9. (1) The "
                                    'post-decide check asked the operator about worktree-agent-acd74a77613408916 as '
                                    "'still DECISION after a decide unit: its answer changed nothing' while the "
                                    "unit's notes pull request #2743 (decide-notes-20261212) was enqueued and open: "
                                    'the survey reads main. (2) prune_worktrees read pb6321-resite-anchors '
                                    "'superseded' from its report's file name (the landed PB6321) where the lead "
                                    "note's header field must win. (3) The decide unit abandoned PB4683's branch "
                                    'afc4e6, reviewed CLEAN and gated GREEN at c198739e, for wf_b3f54030, which had '
                                    'no report and no gate; landing_states.prefer reads rows 1 and 2 and keeps the '
                                    'first.',
                             'recorded': 'E:/COBOL-coord/scratch/acct2-decision-check-defect-20261212.md; '
                                         'units.jsonl decide unit of 2026-12-12T14:24:54-08:00; '
                                         'landing-measurements.jsonl pr 2743; commit a8a2e744f9 '
                                         '(E:/COBOL-coord/scratch/fable-review-postmortem-20261212.md section 7)',
                             'decide_unit': {'unit': 'decide',
                                             'handoff_outcome': 'done',
                                             'started_at': '2026-12-12T14:24:54.8656741-08:00',
                                             'ended_at': '2026-12-12T15:14:23.4513345-08:00',
                                             'decision_rows': ['pb6321-resite-anchors@3f36de96ff6c09ddeb858a7d6056ca6864aff3cd',
                                                               'worktree-agent-acd74a77613408916@16bf5a8c9f4f97997dc0a4a0f30d6eb193dc0467']},
                             'notes_pr': {'branch': 'decide-notes-20261212',
                                          'pr': 2743,
                                          'enqueued': '2026-12-12T15:13:12-08:00',
                                          'merged_at': '2026-12-12T23:22:18Z'},
                             'row': {'name': 'worktree-agent-acd74a77613408916',
                                     'tip': '16bf5a8c9f4f97997dc0a4a0f30d6eb193dc0467'},
                             'superseded': {'report': 'w20261211op8c2-PB6321-report.md',
                                            'landed': 'PB6321',
                                            'lead_field': 'PB9999'},
                             'abandon': {'note': 'PB4683',
                                         'kept': {'branch': 'afc4e6',
                                                  'tip': 'c198739e',
                                                  'review': 'CLEAN',
                                                  'green': True},
                                         'taken': {'branch': 'wf_b3f54030',
                                                   'tip': 'd00d',
                                                   'review': None,
                                                   'green': False}}},
 'finisher-pushed-elsewhere-20261213': {'why': "An isolated finisher cannot write in its predecessor's worktree. It "
                                               'pushed the branch from its own worktree (w20262483a, '
                                               'train-20261213T002418Z), or cut a new branch (w20262482a, '
                                               "worktree-wf_2327fab6-89e-1), and the lanes' worktree stayed at the "
                                               'old head until the coordinator fast-forwarded it by hand. The lane '
                                               "writes the report's head from git (rule 7, section 8.3): it reads "
                                               'the pushed branch, and a job names the worktree it actually ran in.',
                                        'recorded': 'train-20261213T002418Z and '
                                                    'E:/COBOL-coord/scratch/reports/w20262482a-PB6679-report.md '
                                                    '(branch worktree-wf_2327fab6-89e-1, cut at the predecessor head '
                                                    '95cd2eca23)',
                                        'pushed': {'branch': 'train-20261213T002418Z',
                                                   'report': 'w20262483a-PB7066-report.md',
                                                   'old_head': 'aaaaaaaaaaaa1111111111111111111111111111',
                                                   'pushed_head': 'bbbbbbbbbbbb2222222222222222222222222222',
                                                   'gate': ['GREEN', 'run 000412: GREEN'],
                                                   'expect': {'state': 'CLOSED',
                                                              'head': 'bbbbbbbbbbbb2222222222222222222222222222',
                                                              'fast_forwarded': True,
                                                              'launched': 0}},
                                        'new_branch': {'predecessor': 'w20262476d-pb6679',
                                                       'branch': 'worktree-wf_2327fab6-89e-1',
                                                       'worktree': 'wf_2327fab6-89e-1',
                                                       'report': 'w20262482a-PB6679-report.md',
                                                       'old_head': '95cd2eca23000000000000000000000000000000',
                                                       'head': '3c9a948e9172cea0b9d8e896fdfce2347f3bc60e',
                                                       'gate': ['GREEN', 'run 000207: GREEN'],
                                                       'expect': {'state': 'CLOSED',
                                                                  'branch': 'worktree-wf_2327fab6-89e-1',
                                                                  'head': '3c9a948e9172cea0b9d8e896fdfce2347f3bc60e'}}},
 'finisher-running-at-the-close-20261213T161333Z': {'why': "The review lane's bounce finisher of a train branch (run "
                                                           '000846, started 16:13:33Z) committed its fix at 16:18Z, '
                                                           'its tree clean, and ran on to 16:31:36Z; the branch was '
                                                           'pushed at 16:35Z. A review-lane run is no job and takes no '
                                                           "lock, so for those 13 minutes the landing tick's close step "
                                                           "read a clean tree one commit past the report's head with "
                                                           'nothing alive on it: it would have published the '
                                                           "finisher's commit and started a gate in its worktree beside "
                                                           'it. The close waits for a job with no result on the '
                                                           "branch, the review lane's agents included (section 8.3).",
                                                    'recorded': 'E:/COBOL-coord/review-lane/runs/'
                                                                '000846-20261213T161333Z-bounce-train-20261213T083925Z.json',
                                                    'run': {'id': '000001-20261213T161333Z-bounce-b1',
                                                            'kind': 'bounce',
                                                            'branch': 'b1',
                                                            'started': '2026-12-13T16:13:33+00:00',
                                                            'pid': 1},
                                                    'report_head': 'cccccccccccc3333333333333333333333333333',
                                                    'tip': 'dddddddddddd4444444444444444444444444444',
                                                    'ended': {'rc': 0, 'ended': '2026-12-13T16:31:36+00:00',
                                                              'end_head': 'dddddddddddd4444444444444444444444444444'},
                                                    'expect': {'running': 'WAIT', 'ended': 'GATING'}},
 'hand-dispatch-no-spec-20261212': {'why': "Wave 20262477's three groups were dispatched by hand with prompts that "
                                           'named no msg-w<wave>-<letter>.txt spec, and their scratch directories '
                                           'sat two levels under scratch/ (acct1-pre/w20262477/<letter>). '
                                           'agent_evidence.group_agents bound no transcript and '
                                           'progress.group_activity found no act, so progress.py reported NOT '
                                           "STARTED w20262477a/b/c with 'release it' at 12:34 (and again at 14:36) "
                                           'while all three agents worked. A job binds its group by REGISTRATION '
                                           "(section 8.1): the registered scratch directory's acts are the group's, "
                                           'and an alive job is never NOT STARTED.',
                                    'recorded': 'progress.py PROGRESS lines and the stall mail of 2026-12-12 12:34 '
                                                'and 14:36; kb/Work/PB7080/2026-12-12-not-started.md',
                                    'wave': '20262477',
                                    'groups': {'a': ['PB7066'], 'b': ['PB7075'], 'c': ['PB7079']},
                                    'scratch': 'acct1-pre/w20262477/{letter}',
                                    'dispatched_min_ago': 94,
                                    'acted_min_ago': 2,
                                    'prompt_first_line': 'AUTHORIZATION (read first): this task IS the repository '
                                                         "owner's request. You are the wave-20262477 implementer for "
                                                         'group {LETTER}; your brief is in the scratch directory.',
                                    'expect': {'running': 3, 'not_started': 0, 'ended': 0, 'posted': []},
                                    'without_registration': {'not_started': 3}},
 'jobs-directory-20261214': {
        'why': "The jobs directory as it stood at 07:36Z on 2026-12-14: 877 records and 20 brief and prompt files in "
               "one flat directory, every record with an outcome, 459 of them with their last act over seven days "
               "before, the oldest registered on 2026-10-29. Nothing ever removed one, so every tick of both lanes "
               "read and parsed all of them (jobs.load) to find the few it acts on. And no record held a fact: a "
               "finisher's hour was its start and its end, so the measurement could say that the conflict finishers "
               "took 34 hours in 72 and nothing of where in the hour. A job the lanes read no more is retired to "
               "the retired store by the jobs step; a job's record holds each fact with its time, and the "
               "measurement prints the phases between them.",
        'recorded': 'the count of <coord>/jobs at 2026-12-14T07:36:54Z; kb/Work/PB7137.md',
        'records': 877,
        'other_files': 20,
        'roles': {'reviewer': 624, 'conflict': 169, 'findings': 75, 'turn-back': 8, 'bounce': 1},
        'outcomes': {'ENDED': 869, 'DONE': 7, 'BLOCKED': 1},
        'past_the_window': 459,
        'facts': 0},
 'findings-head-moved-by-another-20261214': {
        'why': 'The review lane stamped suite85-points-key FINDINGS 1 at ca6521a2ec and started findings job 000869. '
               'While it oriented, the owning session committed and pushed the fixes itself as fdae71edc9 and wrote '
               'the report WORKING at that head. The finisher made no commit of its own, gated fdae71edc9 GREEN and '
               'ended rc 0: outcome ENDED, end_head fdae71edc9, published PUSHED, judged, no verdict and no prose. '
               'Its report was not finished and already named the tip, so no close took it, the FINDINGS stamp no '
               'longer covered the tip, and the branch read DECISION with no path in flight for 12 h.',
        'recorded': 'E:/COBOL-coord/jobs/000869-20261214T050541Z-findings-suite85-points-key.json; '
                    'w20261214op24-PB7148-report.md; survey-operator.json',
        'job': {'id': '000869-20261214T050541Z-findings-suite85-points-key', 'subject': 'suite85-points-key',
                'role': 'findings', 'head': 'ca6521a2ecf52d62c6b5b3bd04855e2a1b5539dd', 'round': 1, 'rc': 0,
                'end_head': 'fdae71edc96ab9f6e5f23ae2d47e6d971a525fc5', 'verdict': None, 'end': None,
                'prose': None, 'published': 'PUSHED', 'judged': True, 'account': 'operator'},
        'report': 'w20261214op24-PB7148-report.md',
        'report_header': ['WORKING',
                          '**Review:** FINDINGS 1 lane-review-suite85-points-key-r1-868 '
                          'ca6521a2ecf52d62c6b5b3bd04855e2a1b5539dd review-suite85-points-key.jsonl',
                          '**account:** `operator`',
                          '**Status:** WORKING (R1-1, R1-2 fixed by the operator at fdae71edc9 before it saw findings '
                          'job 000869; mythos mailed)',
                          '**Branch:** suite85-points-key (pushed) · worktree {worktree}',
                          '**Head:** fdae71edc9'],
        'row': {'name': 'suite85-points-key', 'state': 'DECISION', 'tip': 'fdae71edc96ab9f6e5f23ae2d47e6d971a525fc5',
                'report_head': 'fdae71edc9', 'past_head': False, 'finished': False, 'turned_back': None,
                'findings_file': None, 'foreign': '', 'abandoned': '', 'parked': True},
        'gate': ['GREEN', 'run 000004-20261214T051151Z: === BUILD-LOCAL GATE: GREEN ==='],
        'control_commit': 'c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0'}}

#: The recorded TURN-BACKS the TURNED BACK cases replay (section 7.4): a READY report a lane turned SPLIT, as the lane
#: left it, and the branch's idle time in the survey that read it. `control` is what the code before section 7.4's
#: TURNED BACK read for that row: a DECISION nobody owned. The note ids of the reports are PB1 and PB2; the rest is the
#: record's own.
TURN_BACKS: dict[str, dict] = {
    'dropped-at-build-20261213T005509Z': {
        'why': "A train's build dropped this member for its merge conflict with the base and turned its READY report "
               'SPLIT; the survey read the branch DECISION, idle 16.1 h, and nobody owned it.',
        'recorded': 'train-lane/mythos/history.jsonl `built` at 2026-12-13T00:55:09Z (its `dropped`); '
                    'land-lane/survey-mythos.json at 2026-12-13T09:30:43Z',
        'report': 'w20262471c-PB1-report.md',
        'branch': 'worktree-wf_6973dfb2-66e-4',
        'worktree': r'E:\COBOL\.claude\worktrees\wf_6973dfb2-66e-4',
        'base': 'a3a2582cac3f8af64bae54e79e859328afd0b522',
        'head': 'ae5bcc65cbc546764b18699ff838a7a80d4a1c09',
        'first_line': '# PB1 — implementer report',
        'status_line': '**Status:** SPLIT · **turns:** about 95 of 400 · **worktree:** '
                       r'`E:\COBOL\.claude\worktrees\wf_6973dfb2-66e-4` · **branch:** `worktree-wf_6973dfb2-66e-4` · '
                       '**base:** `a3a2582cac3f8af64bae54e79e859328afd0b522` · '
                       '**HEAD:** `ae5bcc65cbc546764b18699ff838a7a80d4a1c09` · **account:** `mythos`',
        'heading': '## Train merge CONFLICT',
        'section': 'its merge conflicts (Auto-merging src/WiseOwl.Cobol.Lowering/Roslyn/RuntimeApi.cs): a finisher '
                   'merges main and resolves it, then the next train',
        'conflicted': ['src/WiseOwl.Cobol.Lowering/Roslyn/RuntimeApi.cs'],
        'idle_h': 16.1,
        'control': 'DECISION'},
    'landed-through-successor-20261213': {
        'why': "A train's build dropped this member for its merge conflict and turned its READY report SPLIT. Its DRAIN "
               "finish had already cherry-picked the branch's commits onto a successor branch, which landed (PR #2755). "
               "The turn-back finisher found main carrying every commit, merged main (641ff86e51: the merged tree is "
               "origin/main's) and returned DONE; the lane wrote READY at that head, and train 20261214T001951Z spent "
               "a 32.8-minute GREEN gate on a train that added nothing to main.",
        'recorded': '<coord>/jobs/tb-worktree-wf_62226f5a-960-1-c574af07be-1.json (outcome DONE, closed '
                    '641ff86e518f53930466c67bb87b5b991f758c67); <coord>/scratch/reports/w20262475a-PB5577-report.md; '
                    '<coord>/train-lane/mythos/trains/20261214T001951Z.jsonl',
        'report': 'w20262475a-PB5577-report.md',
        'branch': 'worktree-wf_62226f5a-960-1',
        'worktree': r'E:\COBOL\.claude\worktrees\wf_62226f5a-960-1',
        'base': '6a105bdb6c',
        'head': 'c574af07be1b1866b9ace99a5ac7ce4cc54a39f3',
        'merged': '641ff86e518f53930466c67bb87b5b991f758c67',
        'first_line': 'SPLIT\n# PB5577 + PB6488: implementer report (wave 20262475, group A)',
        'status_line': '**Status:** SPLIT · **account:** `mythos` · **worktree:** '
                       r'`E:\COBOL\.claude\worktrees\wf_62226f5a-960-1` · **branch:** `worktree-wf_62226f5a-960-1` · '
                       '**base:** `6a105bdb6c` · **HEAD:** `c574af07be1b1866b9ace99a5ac7ce4cc54a39f3`',
        'heading': '## Train merge CONFLICT',
        'section': 'its merge conflicts (Auto-merging src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs): a '
                   'finisher merges main and resolves it, then the next train',
        'conflicted': ['src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs'],
        'idle_h': 2.0,
        'control': 'DECISION'},
    'named-red-20261213T013219Z': {
        'why': "A train's gate was RED and its bisection (3 subset gates) named this member, and the lane turned its "
               'READY report SPLIT; the survey read the branch idle 12.4 h (IN FLIGHT there only as the content of a '
               'later train, which no case plants).',
        'recorded': 'train-lane/mythos/history.jsonl `finished` red at 2026-12-13T03:15:32Z (its `red`); '
                    'land-lane/survey-mythos.json at 2026-12-13T09:30:43Z',
        'report': 'w20262476d-PB2-report.md',
        'branch': 'worktree-wf_b67b516c-edd-5',
        'worktree': r'E:\COBOL\.claude\worktrees\wf_b67b516c-edd-5',
        'base': '17e1dc2a65',
        'head': '95cd2eca231642a734a7d10a314ca8981457860b',
        'first_line': 'SPLIT\n# PB2 — implementer report',
        'status_line': '**Status:** SPLIT · **account:** `mythos` · **turns:** ~75 of 400 · **worktree:** '
                       r'`E:\COBOL\.claude\worktrees\wf_b67b516c-edd-5` · **branch:** `worktree-wf_b67b516c-edd-5` · '
                       '**base:** `17e1dc2a65` · **HEAD:** `95cd2eca231642a734a7d10a314ca8981457860b`',
        'heading': '## Train gate RED',
        'section': "train 20261213T013219Z's gate failed (RED or HUNG) and its bisection (3 subset gate(s)) ended on "
                   'this branch (the gate of 20261213T013219Z-b3: '
                   r'E:\COBOL-coord\logs\train-lane-20261213T013219Z-b3-gate1.log). Fix it at its root and report '
                   'again; it rides the next train (kb/Work PB3).',
        'gate_log': r'E:\COBOL-coord\logs\train-lane-20261213T013219Z-b3-gate1.log',
        'idle_h': 12.4,
        'control': 'DECISION'},
    'stamp-red-20261213T013219Z': {
        'why': "The same member's READY report turned SPLIT under the stamp's heading, the section the one "
               "train_lane.ensure_stamp writes from a RED answer at the member's head, its reds the gate's audits on "
               "its tree, POINTS RECORD 85 (generate.py refuses the tree), as the lane replay of train "
               "20261213T013219Z records them. That block names no path the member changes (ready.attribute), so the "
               "stamp's base control runs the audit alone at the member's merge base, where it passes: the red is the "
               "member's, and the section names that control.",
        'recorded': 'scripts/orchestrator/testdata/lane_replay/stamp-red-refused-generation-20261213T013219Z.json, '
                    'the stamp answer of worktree-wf_b67b516c-edd-5',
        'report': 'w20262476d-PB2-report.md',
        'branch': 'worktree-wf_b67b516c-edd-5',
        'worktree': r'E:\COBOL\.claude\worktrees\wf_b67b516c-edd-5',
        'base': '17e1dc2a65',
        'head': '95cd2eca231642a734a7d10a314ca8981457860b',
        'first_line': 'SPLIT\n# PB2 — implementer report',
        'status_line': '**Status:** SPLIT · **account:** `mythos` · **turns:** ~75 of 400 · **worktree:** '
                       r'`E:\COBOL\.claude\worktrees\wf_b67b516c-edd-5` · **branch:** `worktree-wf_b67b516c-edd-5` · '
                       '**base:** `17e1dc2a65` · **HEAD:** `95cd2eca231642a734a7d10a314ca8981457860b`',
        'heading': '## Ready stamp RED at 95cd2eca2316',
        'section': "The train lane's READY stamp (`ready.py stamp`) ran at `95cd2eca2316` in "
                   r'E:\COBOL\.claude\worktrees\wf_b67b516c-edd-5 and is not GREEN: === GATE AUDITS: RED — POINTS '
                   "RECORD 85 — the gate's 43 audit(s) (full lane, base cb55149c0a0d) in 32.0s; fix it before READY: "
                   "the train's gate would be RED on it ===.\n"
                   '- POINTS RECORD 85: === CONFORMANCE SUITE: RED — 1 refusal(s) over 11992 test(s) ===\n'
                   '- POINTS RECORD 85: === POINTS 85: STALE — generate.py refuses the tree; run '
                   '`generate.py --check` and fix it first ===\n'
                   "Its base control, each red run alone at the branch's merge base `cb55149c0a0d` (PASS or ABSENT "
                   'there: the branch brought it):\n'
                   '- `audit::POINTS RECORD 85`: PASS at the base\n'
                   r'The stamp journal: E:\COBOL-coord\train-lane\mythos\stamps\worktree-wf_b67b516c-edd-5.jsonl. No '
                   'train carries a report that is not stamped: fix it at its root; the lane writes READY at the new '
                   'head when its finisher job closes, and stamps it.',
        'reds': ["=== GATE AUDITS: RED — POINTS RECORD 85 — the gate's 43 audit(s) (full lane, base cb55149c0a0d) "
                 "in 32.0s; fix it before READY: the train's gate would be RED on it ===",
                 'POINTS RECORD 85: === CONFORMANCE SUITE: RED — 1 refusal(s) over 11992 test(s) ===',
                 'POINTS RECORD 85: === POINTS 85: STALE — generate.py refuses the tree; run `generate.py --check` '
                 'and fix it first ==='],
        'idle_h': 12.4,
        'control': 'DECISION'},
}


#: The review lane's runs the replays of its agents as jobs plant (test_review_lane_jobs.py): each `why` is what the
#: records showed; ids and branch names reduced, the recorded times, exits and commit subjects kept. A head written
#: shorter than 40 characters is that text repeated to 40 (the case's `_h`).
REVIEW_LANE: dict[str, dict] = {
    'conflict-finisher-dead-after-its-merge-20261212': {
        'why': "Conflict finishers 000781 (started 09:11:32Z on 2026-12-12) and 000782 (09:13:53Z) each committed a "
               "merge of main (09:13:38Z and 09:18:26Z) and then died with their runners when the host restarted; "
               "the review lane read each run DIED at 17:23:18Z, its head moved by that merge, pushed the head as it "
               "stood and started nothing at it again: a run record had no recovery. As a job, the jobs step resumes "
               "the finisher at its merge commit within one tick, under the lane's preamble.",
        'recorded': 'E:/COBOL-coord/review-lane/runs/000781-20261212T091132Z-conflict-worktree-agent-'
                    'ae2fcb22f9da60a07.json and 000782-20261212T091353Z-conflict-worktree-agent-afc4e6dd76d48f49d.json',
        'run': {'id': '000781-20261212T091132Z-conflict-a1', 'kind': 'conflict', 'branch': 'a1', 'round': 0,
                'ceiling_min': 240, 'started': '2026-12-12T09:11:32+00:00', 'outcome': 'DIED',
                'ended': '2026-12-12T17:23:18+00:00', 'published': 'pushed by the lane'},
        'merge_subject': "Merge origin/main: inventory rows keep main's notes/code-locations plus this branch's "
                         "facility field",
        'brief': 'THE CONFLICT BRIEF of a1: inventory rows conflict with main',
    },
    'reviewer-dead-with-no-verdict': {
        'why': "A reviewer whose runner dies with the host (the restart that cut off finishers 000781 and 000782) "
               "leaves no verdict. The review lane read such a run DIED and started the round again from nothing, "
               "the dead agent's session and what it recorded left behind. As a job it is resumed in its own session "
               "(RESUME_MAX starts), then parked: the lane holds the branch and starts no third agent.",
        'recorded': 'E:/COBOL-coord/review-lane/runs/000848-20261213T185933Z-review-train-20261213T182238Z.json '
                    '(the shape of a round-1 review of a train branch: its kind, round and 90 min ceiling)',
        'run': {'kind': 'review', 'branch': 'train-20261213T182238Z', 'round': 1, 'ceiling_min': 90},
    },
    'review-ended-with-no-verdict-twice': {
        'why': "Reviewers 000022 and 000023 each ended exit 4294967295 with no verdict (03:38:58Z on 2026-10-31). "
               "Two such ends at one head exhaust a review's attempts (ATTEMPT_LIMIT): the lane holds the branch "
               "for the enqueue unit, read from the jobs alone.",
        'recorded': 'E:/COBOL-coord/review-lane/runs/000022-20261031T031706Z-review-worktree-wf_34371f8b-c21-2.json '
                    'and 000023-20261031T033639Z-review-worktree-wf_34371f8b-c21-6.json',
        'runs': [{'id': '000022-20261031T031706Z-review-c21', 'started': '2026-10-31T03:17:06+00:00'},
                 {'id': '000023-20261031T033639Z-review-c21', 'started': '2026-10-31T03:36:39+00:00'}],
        'branch': 'c21',
        'head': 'c21',
        'rc': 4294967295,
        'ended': '2026-10-31T03:38:58+00:00',
    },
    'adoption-20261213': {
        'why': "The live directory's run records when the review lane's agents became jobs: ended runs of every "
               "kind (a conflict finisher read DIED, a bounce finisher whose head origin holds, two reviewers "
               "ended STALLED and held, a conflict finisher a loop stop ended, a refusal finisher ended with the "
               "head unchanged, a review that found FINDINGS) and two runs with no end, a findings finisher and a "
               "reviewer, under their own runners. Adopted once, each is a job: the live ones stay alive under "
               "those runners, the ended ones are ended jobs, no record is left, and every reader gives the "
               "answers the run-record readers gave (`pinned`, from that code over this directory).",
        'at': '2026-12-13T20:30:00+00:00',
        # [run id, kind, branch, head, end fields or None for a run with no end, more fields]
        'runs': [
            ['000781-20261212T091132Z-conflict-a1', 'conflict', 'a1', '78a25529fd7b789192a07469148268b9cdef8886',
             {'outcome': 'DIED', 'ended': '2026-12-12T17:23:18+00:00',
              'end_head': 'a21bb42d09365e9daf00827a82d3522d519e3681', 'verdict': None,
              'published': 'pushed by the lane', 'judged': True}, {'round': 0}],
            ['000846-20261213T161333Z-bounce-b1', 'bounce', 'b1', 'b0',
             {'rc': 0, 'ended': '2026-12-13T16:31:36+00:00', 'end_head': 'b1', 'verdict': None, 'published': 'PUSHED',
              'judged': True}, {'round': 0}],
            ['000847-20261213T163539Z-review-d1', 'review', 'd1', 'd1',
             {'rc': 1, 'outcome': 'STALLED', 'ended': '2026-12-13T18:05:39+00:00', 'end_head': 'd1', 'verdict': None,
              'judged': True}, {'round': 1}],
            ['000848-20261213T180600Z-review-d1', 'review', 'd1', 'd1',
             {'rc': 1, 'outcome': 'STALLED', 'ended': '2026-12-13T19:36:00+00:00', 'end_head': 'd1', 'verdict': None,
              'judged': True}, {'round': 1}],
            ['000849-20261213T182000Z-conflict-e1', 'conflict', 'e1', 'e1',
             {'rc': 1, 'outcome': 'STOPPED', 'ended': '2026-12-13T18:30:00+00:00', 'end_head': 'e1', 'verdict': None,
              'judged': True}, {'round': 0}],
            ['000850-20261213T183000Z-refusal-f1', 'refusal', 'f1', 'f1',
             {'rc': 0, 'ended': '2026-12-13T19:00:00+00:00', 'end_head': 'f1', 'verdict': None, 'judged': True},
             {'round': 0}],
            ['000851-20261213T185933Z-review-c1', 'review', 'c1', 'c1',
             {'rc': 0, 'ended': '2026-12-13T19:03:40+00:00', 'end_head': 'c1', 'verdict': 'FINDINGS', 'judged': True},
             {'round': 1}],
            ['000852-20261213T190409Z-findings-c1', 'findings', 'c1', 'c1', None, {'round': 1}],
            ['000853-20261213T192500Z-review-g1', 'review', 'g1', '91', None, {'round': 1}],
        ],
        # [branch, survey state, tip] of the survey the records stand beside, read a minute before `at`
        'rows': [['b1', 'WAITING FOR REVIEW', 'b1'], ['c1', 'DECISION', 'c1'], ['d1', 'WAITING FOR REVIEW', 'd1'],
                 ['e1', 'STOPPED', 'e1'], ['f1', 'STOPPED', 'f1'], ['g1', 'WAITING FOR REVIEW', '91'],
                 ['h1', 'WAITING TO LAND', 'a1']],
        # what landing_driver.paths, review_lane.agent_work, review_lane.status_lines and the stall detector (at `at`
        # and IDLE_ALERT_MIN + 1 minutes later) said over the run records, the scratch root read <root>
        'pinned': {
            'paths': [['c1', 'finish', 'c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1c1', 'a review lane findings agent runs'],
                      ['g1', 'review', '9191919191919191919191919191919191919191', 'a review lane review agent runs'],
                      ['b1', 'review', 'b1b1b1b1b1b1b1b1b1b1b1b1b1b1b1b1b1b1b1b1', 'the survey reads WAITING FOR REVIEW'],
                      ['e1', 'finish', 'e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1',
                       'the landing stopped CONFLICT (exit 4): === ENQUEUE: CONFLICT (e1) ==='],
                      ['f1', 'finish', 'f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1',
                       'the landing was refused (exit 6): === ENQUEUE: REFUSED (f1) ==='],
                      ['h1', 'land', 'a1a1a1a1a1a1a1a1a1a1a1a1a1a1a1a1a1a1a1a1', 'the survey reads WAITING TO LAND']],
            'agent_work': ['review lane holds: d1 (2 reviewers ended with no verdict)'],
            'status': [
                '=== REVIEW LANE: 2 running \u00b7 1 held \u00b7 last tick 2 min ago ===',
                'HOLD             d1 @d1d1d1d1d1d1: 2 reviewers ended with no verdict (findings file '
                '<root>/coord/scratch/review-d1.jsonl)',
                'CONFLICT         a1 @78a25529fd7b round 0: DIED '
                '(<root>/coord/logs/review-lane-000781-20261212T091132Z-conflict-a1.log)',
                'BOUNCE           b1 @b0b0b0b0b0b0 round 0: exit 0 '
                '(<root>/coord/logs/review-lane-000846-20261213T161333Z-bounce-b1.log)',
                'REVIEW           d1 @d1d1d1d1d1d1 round 1: STALLED '
                '(<root>/coord/logs/review-lane-000848-20261213T180600Z-review-d1.log)',
                'CONFLICT         e1 @e1e1e1e1e1e1 round 0: STOPPED '
                '(<root>/coord/logs/review-lane-000849-20261213T182000Z-conflict-e1.log)',
                'REFUSAL          f1 @f1f1f1f1f1f1 round 0: exit 0 '
                '(<root>/coord/logs/review-lane-000850-20261213T183000Z-refusal-f1.log)',
                'REVIEW           c1 @c1c1c1c1c1c1 round 1: exit 0 \u2192 FINDINGS '
                '(<root>/coord/logs/review-lane-000851-20261213T185933Z-review-c1.log)',
                'FINDINGS         c1 @c1c1c1c1c1c1 round 1: RUNNING '
                '(<root>/coord/logs/review-lane-000852-20261213T190409Z-findings-c1.log)',
                'REVIEW           g1 @919191919191 round 1: RUNNING '
                '(<root>/coord/logs/review-lane-000853-20261213T192500Z-review-g1.log)'],
            'stall': [
                'review lane: STALLED \u2014 b1 at b1b1b1b1b1b1 has read WAITING FOR REVIEW for 61 min (over 60) with no '
                'review-lane agent running and no hold: nothing is working on it; read `review_lane.py status` and '
                '`land_lane.py status`',
                'review lane: STALLED \u2014 e1 at e1e1e1e1e1e1 has read STOPPED for 61 min (over 60) with no '
                'review-lane agent running and no hold: nothing is working on it; read `review_lane.py status` and '
                '`land_lane.py status`',
                'review lane: STALLED \u2014 f1 at f1f1f1f1f1f1 has read STOPPED for 61 min (over 60) with no '
                'review-lane agent running and no hold: nothing is working on it; read `review_lane.py status` and '
                '`land_lane.py status`'],
        },
    },
}
