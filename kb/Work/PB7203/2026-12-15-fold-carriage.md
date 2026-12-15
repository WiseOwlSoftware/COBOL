# PB7203 — the subject fold, last part: the survey's carriage and state rule read the fold

The readers addendum (`2026-12-15-fold-readers.md`) left four entries of the drift test's `DERIVED` table "moves at step
4": `prune_worktrees.lifecycle`, `prune_worktrees.contained`, `answered_by_carrier` and `inflight.branch_carrier.carried`.
This part moved them together; the table now holds no "moves at step 4" entry and its reason form admits steps 5 to 10
only, so step 4 is done.

## Moved to the fold

| Decider | Rule | Now |
|---|---|---|
| the fold's batched ancestry | (none: each reader asked `graph.beyond` or `graph.is_ancestor` itself) | `subject.held(carrier, rev, graph)`: `contains` for many pairs over one `git_batch.Ancestry` (one resolve, one `git log` of every tip; each pair from memory). `subject.carries`: the carriage rule (below) |
| `prune_worktrees.contained` | a candidate's tip inside a reported carrier's (not the same commit), else a train's for a READY member, else a hand integration's (the same commit too, unless both are integrations) | its three arms are the carriers of one question each, asked of `lane_import.carried_by_ancestry` in that order; the arm gives the carrier's kind (`Kind.SUBMISSION`, `TRAIN`, `INTEGRATION`), and the fold folds the answer as CARRIED |
| `inflight.branch_carrier.carried` | a finished branch, not on main, of which the branch is an ancestor (`Ancestry.is_ancestor`, injected) | `branch_carrier(reports, classify, graph)` asks `lane_import.carried_by_ancestry`; the injected `is_ancestor` is gone (plan_wave and test_planner pass the graph) |
| `answered_by_carrier` (through `findings_answered_by`, `review_answers`) | a CLEAN review's head reaches the findings' head beyond main (`graph.beyond`, by prefix) | `subject.held(review head, findings head, graph)` |
| `prune_worktrees.lifecycle` | content on main, a pull request queued, bounced (a foreseen conflict, a red check, a conflict with main, a removal) | `pr_bounce` measures the bounce at the tip; `lane_import.survey_subject` folds the row's facts (SUBMIT, BOUNCED or QUEUED, NOTHING TO LAND); the lifecycle reads `on_main` and the progress for LANDED, ENQUEUED and BOUNCED, and the report index's fold readings (READY, unstamped, finished) as before. Its other words are the survey's display (a live lock, a dispatch ledger group, a fresh or detached worktree, a shelved train, DECISION, the two WAITING states, NOT QUEUED) |

## Where they disagreed

6. **Two names for one commit.** The survey's `contained` read two fix-lane branches at one commit as carrying nothing
   (`c.tip != r.tip`); the planner's `branch_carrier` asked `Ancestry.is_ancestor`, which reads a commit beyond main as
   its own ancestor, so two finished branches at one commit each carried the other, and a SPLIT branch at a finished
   branch's commit was carried by it, so a twin's FINDINGS could be read as answered by the other twin's CLEAN review
   of the same commit (`answered`, plan_wave). One rule now (`subject.carries`): two of one kind at one
   commit carry nothing; a train or a hand integration (a carrier by construction) carries a subject of another kind at
   its very commit, as the survey's train and integration arms did. A branch whose commits another, outranking branch
   holds is still carried by the planner's replay arm (`replay_view`, patch equivalence, ranked so no two carry each
   other), which covers the twin. Replay: `scripts/selftests/pipeline/lane_import/test_import.py` case_g (the twins:
   `Ancestry.is_ancestor` True both ways, `carried_by_ancestry` carries neither), and
   `scripts/selftests/pipeline/subject/test_fold.py` case_j (the rule's six shapes over a scratch repository's graph,
   and `held` against `contains` for every pair of tips beyond main, with the graph's repository taken away after its
   one read). No record of a plan this changed was found; the disagreement is read from the two rules.

The survey's own self-test (`prune_worktrees.py --self-test`), which plants every carriage shape the survey reads (a
predecessor its successor merged, a train's READY member, a hand integration in each state, a replayed branch, the
findings answered by a carrier's review) and every pull request state, answers as before over the fold.
