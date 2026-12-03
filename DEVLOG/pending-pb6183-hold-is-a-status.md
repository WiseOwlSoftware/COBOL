## PB6183: a hold is a status, and a prose-only hold is refused

Wave 20262303's plan had one group: PB5900, owner-held for 2014, planned for the 13th time. Its hold lived only in the title and
the opening line, so `waiting_on`, `work.py next` and the planner treated it as ready. The unit launched nothing and fixed the
cause. PB5900 is now `status: owner`, the hold the register already reads. `work.py check` refuses an open or half note whose
title (unquoted) or opening line says "NOT to be fixed now". The work selftest's new case 25 pins this.
