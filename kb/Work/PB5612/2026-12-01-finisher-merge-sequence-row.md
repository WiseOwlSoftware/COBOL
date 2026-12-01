**2026-12-01, the review finisher (merge of origin/main ad86cf43a7): row `2002-GR-14.8.23.3-6` closes with the rest.**

Main added the row on 2026-11-15 (the golden-2002-9 integrator's addendum beside this one): a MERGE whose USING records are
out of KEY order raises EC-SORT-MERGE-SEQUENCE, and at 2002 a USE procedure that completes normally must end the run unit
(§2002:14.8.23.3 GR6; §2002:14.5.12.1.2 item 2; both `cite.py --check` OK). The mechanism is this note's one predicate,
so the merged build already behaves: the integrator's repro `g2mrg6n-normal-completion.cob` prints
`SM=EC-SORT-MERGE-SEQUENCE` and ends with exit 1 at `--std 2002` and `--std 2014`, and continues (`AFTER`, three CLOSE
results of 42) at `--std 2023` (`run_probe.py` runs under `E:/COBOL-coord/scratch/findings-worktree-wf_f60b9cb3-27d-6/runs`).

The witness is `14.8.23@2002-MERGE-STATEMENT/pb5612_merge_sequence_normal_completion_2002` (accept [2002]); main's resuming
twin `g2mrgs6-merge-sequence-closes` is unchanged. `record_verdicts.py --edition 2002` recorded the row CONFORMS
(2002 GAP 1026 to 1025).

The merge also moved this note's behaviour to `DialectBehavior` 77 and VCR row 7.133, because main took 24 and 7.80
for other changes.
