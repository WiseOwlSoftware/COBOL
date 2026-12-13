## A lone READY branch waits only while a branch of its account could join its train (PB7132)

**The incident.** `w20262486c-jobs` (account `mythos`) was READY at f98ea1e0b0 from 17:41Z. The train lane planned train
`20261213T182238Z` 41 minutes later, "the one READY branch has waited 41 min (train.lone_wait_min 40)". The survey that
tick wrote held no branch that could have joined it. The one other branch of the account in flight, `w20262477c-pins`, is
built on jobs: their merge base, jobs' earlier head 2120cb2be3, is not on main. Three `worktree-wf_b67b516c-edd-*` rows
read IN FLIGHT only because another branch replays them, and every other IN FLIGHT row had no owner. `train.train_due`
bet the bound on a partner without asking whether one could come, so a serial build paid the whole bound once per branch.

**The rule (DESIGN-landing-pipeline.md section 6.1).** `train.possible_partners` is a pure function. It names the rows of
the landing tick's survey that could join a lone train. Each such row is owned by the lane's account and reads IN FLIGHT
by its own work. It holds no READY report and shares no unlanded commit with the lone tip. `train_due` takes the
partners. With none, the train is due at once, docs-only or not, and its reason says no branch of its account could join.
With some, the bound applies (`lone_wait_min`, or `docs_lone_wait_min` for a docs-only diff). A survey that is missing,
unreadable, has no readable time or is older than `land_lane.SURVEY_MAX_AGE_MIN` answers unknown, and the bound applies.
The lane reads the survey through a new effect, `tick_survey` over `land_lane.view`, and asks the ancestry through
another, `shares_unlanded`. The waiting line names the partners (three, then a count) or says why the survey was not
read. A train of one records `partners` on its `planned` event. `land_lane.row_dicts` writes each row's `carrier` (the
branch it lands through) for rule 2, and `land_lane.tick` is unchanged. `model_rules.json` `train._doc` and `wait_source`
say what the wait is for.

**The evidence.** `test_train_lane.py` case_041 replays the train from the saved survey's rows. It plans at minute 0 with
partners [] and asks the ancestry of pins alone. The bound alone, the old rule, still waits at minute 0 and gives the
recorded why at 41 minutes. Cases 042 to 046 and `test_train.py` case_027 cover the controls. They are an independent
partner (the bound, named on the line), the other account and owner unknown, a carrier, a DECISION, READY branches left
out as waits-on and stale, a carried member, a shared commit, the survey unread, two READY branches, docs-only with and
without a partner, the survey reader's refusals and the ancestry on a scratch repository.
