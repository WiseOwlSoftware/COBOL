# Conformance fix queue — the work register

> ⛔ **This file holds no queue. The work register is `kb/Work/` — one note per item — and its views are `work.py`
> subcommands.**

## Where things are

- **`kb/Work/`** — the register. One note per item, tracked in git, frontmatter carrying `kind`, `status`,
  `severity`, `area` and the harm flags. The forensic prose — repro, citation, why a previous summary was wrong —
  is in each note's body.
- **The views** — `work.py` subcommands: `next` (Fix next), `blocked`, `unharmed` (open, no harm flag set), `analyses`,
  `landed`, `upstream` and `stats`.
- **`scripts/spec/work.py`** — `check` validates the register, `next` prints the ranked list (session-probe
  shows it every session), `stats` counts it.

"What is left to do" is authored in one place. When several artifacts each claim to be the source of truth, none is, and
a work list cannot see a defect that lives inside a paragraph of another document.

## The ranking rule

`Fix next` = **not landed AND (wrong-answer OR crashes) AND not blocked** — ranked by what a defect does to a
user's program, never by its severity label. A `FUNCTION LENGTH` that is silently wrong and a rule-id numbering
defect with zero wrong answers can both be `[MAJOR]`; this filter drops the numbering defect off the list entirely.
