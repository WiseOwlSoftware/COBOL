## Entry 4266 — 2026-12-02 02:39 PST — The resume unit of 2026-12-02 02:29 finds every DECISION decided; PB6655 files the census output that started it

The loop started a resume unit only because `next_unit.py` rule 3 saw two untracked census files in E:\COBOL
(`docs/rearchitecture/evidence/arch-census/be8b678b3a….json` and `….findings.json`). Account 1's PB1754 lane had
written them at 02:19 for its R2 pin. The unit left them in place, since they are that lane's frozen evidence. It
re-classified the 36 worktrees: 12 in flight, 3 landed and still inside their idle window, and 21 DECISION rows. Each of
the 21 already had a recorded `finish` decision in kb/Work. `worktree-wf_03ab6c0e-d2b-1` no longer exists; PB6647 and
PB6648 landed through a35-1 (#2288). kb/Work PB6655 records the cause.

