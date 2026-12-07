## Entry 4473 — 2026-12-07 01:55 PST — Three follow-up notes from the review of the PB6498, PB6771 and PB6851 train

The round-1 review of train-20261207T091055Z (PR #2495; CLEAN, findings in
`E:\COBOL-coord\scratch\review-train-20261207T091055Z.jsonl`) left four leads. One (R1-3, a message-only edit to a method
in account 1's held PB6472 wave) was mailed to account 1; the other three are filed:

- **PB6858** (1985, misleads diagnosis): `COMPUTE A = "5" ON SIZE ERROR` at `--std 85` is still refused as a
  boolean-expression COMPUTE (COBOL2269) by the conditional-phrase selector, the shape PB6851 left; 1985 has no boolean
  COMPUTE.
- **PB6859** (1985, process only): no test pins PB6498's refusal of a reference to a duplicated section-name.
- **PB6860** (2002, under-rejects): a subscripted RELATIVE KEY is accepted at 2002 though §2002:12.3.4.13.2 SR1 allows
  only qualification, and the external-item identity's redundant Occurrence part then turns it into a misleading COBOL1575.

