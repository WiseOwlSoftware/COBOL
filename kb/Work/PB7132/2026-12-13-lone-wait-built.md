# PB7132 — built: a lone READY branch waits only while a branch of its account could join its train

**What landed** (branch `pb7132-lone-wait`, built on `w20262486c-jobs` at f98ea1e0b0): the rule of
DESIGN-landing-pipeline.md section 6.1, with section 6, the PLANNED row of 7.2 and DESIGN-orchestrator-loop.md 17.6.

**The sites.**
- `scripts/orchestrator/train.py` (`possible_partners`): the four rules over the survey's rows, the ancestry asked only
  of the rows the first three admit.
- `scripts/orchestrator/train.py` (`train_due`): takes `partners`. None: due at once, docs-only or not. Some, or unknown
  (`None`): the bound.
- `scripts/orchestrator/train_lane.py` (`Effects`, `PHASE_EFFECTS`): the plan phase's `survey` and `shares` effects.
- `scripts/orchestrator/train_lane.py` (`plan`, `lone_partners`, `waits_for`): the partners of a train of one, the waiting
  line that names them or says why the survey was not read, and `partners` on the `planned` event.
- `scripts/orchestrator/train_lane.py` (`tick_survey`, `shares_unlanded`, `real_effects`): the real effects.
- `scripts/orchestrator/land_lane.py` (`row_dicts`): each row's `carrier`.
- `scripts/orchestrator/lane_replay.py` (`World`): the planted `survey` and `shares`.
- `scripts/orchestrator/model_rules.json` (`train._doc`, `train.wait_source`).

**The witness tests.** `scripts/selftests/orchestrator/train_lane/test_train_lane.py` case_041 replays train
20261213T182238Z from the rows of its survey; cases 042, 043, 044, 0450, 0451 and 046 are the controls, the survey
reader and the ancestry; `scripts/selftests/orchestrator/train/test_train.py` case_027 holds the pure rule. Each fails
on the code before the change. With the base's `train.py`, `train_lane.py` and `land_lane.py` under this branch's tests
(the planted effects the base lacks dropped), 8 of 8 fail. With this branch's code but `train_due` handed `None` (the
bound alone behind the new plumbing), 4 of 8 fail at their due-at-once expectations (027, 041, 043, 046). The other four
hold under either rule: the bound with a partner, the unread survey, the reader and the ancestry. They fail on the old
code because it names no partner, reads no survey and asks no ancestry.

**Left, and whose.**
- The acceptance figure, read from the train journals after the landing (the briefing session): see the note.
- Rule 1 reads the survey's `owner`, which `prune_worktrees.assign_owners` reads from a report only. A branch of the
  account whose worker has written no report yet reads no owner, so it is no partner: a lone READY branch does not wait
  for a sibling of its wave still at work. The recorded case needs this reading, since eleven report-less builder
  branches read IN FLIGHT beside it. If the journals show lone trains planned at once while a report-less branch of the
  account turned READY within the bound, the survey's ownership pass must read the owner of a report-less branch. That
  change lies outside this note.

**The acceptance figure.** Over both accounts' train journals planned after the landing, no `planned` event whose `why`
is the lone bound (`train.lone_wait_min` or `train.docs_lone_wait_min`) while its survey held no possible partner.
Every such event carries `partners`, non-empty or null (the survey unread), and the null ones are counted.
