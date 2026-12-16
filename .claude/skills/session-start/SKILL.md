---
name: session-start
description: WiseOwl COBOL live state - where to read it when a session starts or someone asks "where are we" or "what is next" - the state probe, the ranked work list and the account's resume file.
---

# Session start

Live state is computed, not remembered. It lives in three places:

- **The probe:** `python scripts/session_probe.py` prints the branch and tree state, the mailbox status for this
  session (`python scripts/orchestrator/mailbox.py list --inbox <lane>` reads the messages), the next free diagnostic
  code, the suite and inventory counts, the work list, and the latest CI and nightly verdicts on main.
- **The work list:** `python scripts/spec/work.py next` ranks the open `kb/Work/` notes by what each does to a user's
  program (wrong answer, crash, legal source rejected, illegal source accepted, misleading diagnostic). `work.py
  check` says whether the register is well-formed; `blocked`, `unharmed`, `analyses`, `landed`, `upstream` and `stats`
  are its other views.
- **The resume file:** the account's memory index (`START HERE`) names it. Its last `RESUME HERE` block says what this
  account was doing and what comes next.

`docs/REARCHITECTURE_PLAN.md` §0 holds live state and owner decisions; it is not a work list.
