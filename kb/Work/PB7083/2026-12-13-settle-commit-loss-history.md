## After a settle the loss history the verdict judges by is the settle commit's

Found merging `pb7083-settlers-left` onto the pins half (`acct1-pipeline-p`). `Gate._gate` read the loss history of the
UNJUDGED TWICE rule (PB7074; DESIGN-landing-pipeline.md section 3.1), the record's `unobserved_before`, `hung_before`
and `died_before`, once, from the carry at the keys of the head the gate began with. `Gate._settle` fixes every
target's key and the passes carried again at its settle commit, and left the three maps as they were:
`pb7083-settlers-left` alone did so for `unobserved_before`, and merged with the pins half's `hung_before` and
`died_before` it held for all three.

In a gate that settled, RepoDrift (the target whose key the edges settle moves) was judged against runs at another key,
both ways:
- a loss at the head the gate began with turned a first loss at the settle commit into RED — UNJUDGED TWICE, and a
  pass there into a case observed again, which holds the train's release until a `flaky_cases` defect names it;
- a loss an earlier run left at the settle commit's key was missed: a second loss there read as a first (one more gate
  before the red), and a pass there held no release.

The rule: a loss counts against a case only at the key it was observed at. `Gate._losses_carried` sets the three maps
from a carry, empty when no run qualifies; `Gate._gate` calls it with the carry at the head the gate began with, and
`Gate._settle` again with the carry at the settle commit's keys. `PassCarry.carry` has no other caller, and nothing
else reads a map filled once. Section 3.1 says it.

The replay, `scripts/selftests/gate/test_settle_step.py`:
- `case_05_a_loss_at_the_head_the_gate_began_with_is_another_key_s`: a loss at tree-1, then a gate that settles; a loss
  at the settle commit is NOT RUN [unobserved], and a pass there holds nothing.
- `case_06_a_loss_left_at_the_settle_commit_s_key_counts_there`: a gate that settles and loses N.Drift.A at its settle
  commit, then another that settles to the same tree; a second loss is RED — UNJUDGED TWICE, and a pass is observed
  again.

With `_settle`'s call of `_losses_carried` removed, each case fails 2 of its 3 expectations (case 05 reads RED —
UNJUDGED TWICE and holds the release; case 06 reads NOT RUN [unobserved] and holds nothing). With that call emptying
the three maps instead, case 05 passes and case 06 still fails 2 of 3: it is the case that keeps a real second loss.
