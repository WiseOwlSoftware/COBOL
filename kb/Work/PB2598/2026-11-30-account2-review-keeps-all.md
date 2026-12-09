# PB2598 addendum — account 2's weekly review, 2026-11-30: nothing pruned

The owner ran `/skill-doctor` (now the Stats tab of `/plugins`) in an account 2 operator session on 2026-11-30. It
flagged five "loaded but never used" project entries: `kb-sync`, `new-construct`, `fuzz-triage`,
`spec-grammar-conformance` and `spec-grammar-impact`. Decision: keep all five.
- `fuzz-triage`, `spec-grammar-conformance` and `spec-grammar-impact` are saved workflows (`.claude/workflows/*.js`), not
  skills. They run through the Workflow tool, so the Skill use count never records them. `scripts/fuzz_triage.py` drives
  the first.
- `kb-sync` and `new-construct` are named by `scripts/hooks/session_start.py` and `land-a-fix` as the procedure for
  their step. A count of zero means sessions ran their scripts directly, not that the procedure is dead. Each costs
  about 80 tokens a turn.
Account 1's 2026-11-29 review did not cover account 2, because account 2 also enables the `github` and `superpowers`
plugins (`account.skill_set`). This review covers it, and the stamp
`C:/Users/brent/.claude-acct2/wiseowl-cobol-skill-doctor.stamp` was touched.
