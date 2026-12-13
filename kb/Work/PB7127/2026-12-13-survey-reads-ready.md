# PB7127 — built: the survey reads READY where the train lane takes the branch

**What landed.**
- `scripts/prune_worktrees.py` (`lifecycle`): the READY arm reads `reports.same_commit` of the report's HEAD and the tip,
  the train lane's own test (`train.ready_branches`); a READY report the tip moved past reads IN FLIGHT while fresh,
  then DECISION naming the commits since its HEAD (one commit and more, mechanical commits only, or a HEAD that is no
  commit of the branch).
- `scripts/prune_worktrees.py` (`survey`, its `coverage`): `report_since` measured for a finished or a READY report;
  (`Row`): the field's comment says so.
- `scripts/prune_worktrees.py` (`contained`): a released train carries its READY members whatever its own state.
- `scripts/prune_worktrees.py` (`verdict`, `main`): the READY count and `--brief`'s help.
- `docs/rearchitecture/DESIGN-landing-pipeline.md` section 7.4 (the survey's READY reading, the train's members, the
  tip past a READY report's head) and `docs/rearchitecture/DESIGN-orchestrator-loop.md` 17.1.

**Witness tests.**
- `scripts/prune_worktrees.py --self-test`, its replay of the mythos survey of 20261213T173937Z (coordination directory
  `survey-mythos-20261213T173937Z`, train branch `train-20261213T053532Z`): a real repository, every branch idle 13 h,
  through the real `survey`. `ready-tip` reads READY; `ready-moved` (one commit past) and `ready-noted` (one
  register-only commit past) read DECISION naming it; `ready-carried`, a member of the released train that reads
  DECISION, reads IN FLIGHT carried by it; SPLIT, BLOCKED and NOT STARTED reports at the tip keep `report_since` None.
  The survey's READY rows equal `train.ready_branches`' taken set over the same repository (`['ready-tip']`);
  `landing_driver.paths` over the survey file it writes is `[('ready-tip', 'build')]`; `next_unit.triage` offers the
  `decide` unit neither `ready-tip` nor `ready-carried`. CONTROL: the coverage rule measuring a finished report alone,
  run over the same rows, measures no READY report, so a coverage arm reads no row READY, and `lifecycle` given that
  coverage misreads `ready-moved`'s commit as a HEAD that is no commit of the branch; the coverage as the survey
  measures it would read `ready-noted` READY too, which the train lane refuses.
- `scripts/selftests/orchestrator/train/test_train.py` case_090: the survey's `lifecycle` and `train.ready_branches`
  over one report at two tips agree (READY and taken at the HEAD, neither past it).
- Both fail on the old rules: the same self-tests with base's `coverage`, READY arm and `contained` restored in a
  scratch copy print `=== PRUNE_WORKTREES SELF-TEST: RED (10) ===` and case_090 `got (False, True), want (True, True)`.

**The acceptance figure.** Over the reproduction's planted repository (the replay's shape, seven reports and a train):
base `31effdf22b` reads 0 of the 1 branch the train lane takes READY, `landing_driver.paths` `[]`, and offers the
`decide` unit 6 branches (`ready-tip` and the train's member among them); this change reads 1 of 1, `paths`
`[('ready-tip', 'build')]`, and offers 4. On the live reports at 2026-12-13T18:13Z the train lane takes one READY branch
(`w20262486c-jobs`) and refuses five as carried by a live train. Read by this rule (the survey was not run on the live
repository: its worktree reads run beside the live lanes), that branch reads READY once idle, and the four survey rows
of train 20261213T053532Z's members read IN FLIGHT, carried, where the survey reads them DECISION.

**Left, and why.**
- `close_tip` for a READY report: section 7.4 names `close_tip` the owner of a tip past its report's head, and section
  8.3's step 4 writes `Status: DONE`, which would take a READY branch off the train's path; kb/Work PB7080's closing rule
  reads a finished report alone. Until a close for a READY report is designed (gate the tip, then READY again at it, the
  stamp of W5), the survey's DECISION is that row's owner, the `decide` unit.
- kb/Work PB7078 (W5) rewrites this arm for an unstamped READY report with the coverage test
  (`(rep.ready or rep.unstamped) and rep.head and row.report_since == []`): the merge of the two keeps
  `same_commit(rep.head, row.tip)` for both, or its unstamped arm leaves READY rows the train lane refuses.
- A READY report whose lead note is terminal reads DECISION, as before, while `train.ready_branches` reads no lead and
  takes the branch: two readers of one row, the rule of evidence's (section 7.5, `landing_states.prefer`, W9).
- `land_lane.candidates`' re-arm arm and `rearm_hold` accept a hand re-arm of a READY branch, as they accepted the
  DECISION row it read before: no lane writes one, and kb/Work PB7080 rewrites both lines.
