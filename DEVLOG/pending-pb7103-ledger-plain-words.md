## The Completion Ledger and its tools state results in plain words

The owner asked for every awkward, misleading sentence on the ledger to be rewritten simply. The fix is at each producing
script, words only; every number, verdict and machine-read field is unchanged.

Code reads now name only the nonzero counts ("706 rows owed a read") and say "none owed: every row that needs a code read has a
current one" at zero. The stale-record aside is gone from the sentence (the count stays in the JSON). The unnumbered-text bound
reads "2308 units of unnumbered text have no rule row yet", with no zero GAP term, from one shared wording
(`inventory_view.bound_text`). Not-measured reasons read "this check reads only the 1985 and 2002 texts" and "the inventory has
no 2014 rows yet". The branch survey says "the `mythos` account runs it, not this `operator` account", "changed 22 min ago, too
recent to judge", "every commit is also on X, which lands them", and counts with their nouns in the right number. The ledger cuts
evidence at a word boundary with an ellipsis and states pacing as "10 % of the week's quota used; today's allowance is 14.3 %, so
4.3 points remain today". Audits that printed an alarm sign on a zero count (catalog coverage, doc and code citations, evidence
supersession) print a plain sentence at zero.

Self-tests: edition_status, gen_ledger, owner, inventory_schema, inventory_view, prune_worktrees.
