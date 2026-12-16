---
name: session-start
description: Use at the start of a WiseOwl COBOL session, and whenever asked "where are we" or "what is next" - runs the state probe, reads the ranked work list and the account's resume file.
---

# Session start

Live state is computed, not remembered. Three reads:

1. **The probe:** `python scripts/session_probe.py`. It prints the branch and tree state, the mailbox status for this
   session (`python scripts/orchestrator/mailbox.py list --inbox <lane>` reads the messages), the next free diagnostic
   code, the suite and inventory counts, the work list, and the latest CI and nightly verdicts on main.
2. **The work list:** `python scripts/spec/work.py next` ranks the open `kb/Work/` notes by what each does to a user's
   program (wrong answer, crash, legal source rejected, illegal source accepted, misleading diagnostic). `work.py
   check` says whether the register is well-formed; `blocked`, `unharmed`, `analyses`, `landed`, `upstream` and `stats`
   are its other views.
3. **The resume file:** the account's memory index (`START HERE`) names it. Read its last `RESUME HERE` block: it says
   what this account was doing and what comes next.

`docs/REARCHITECTURE_PLAN.md` §0 holds live state and owner decisions; it is not a work list.

Then start working: `work.py next` and the resume file answer "what now".
