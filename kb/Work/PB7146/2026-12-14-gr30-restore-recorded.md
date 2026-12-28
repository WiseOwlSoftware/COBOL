## PB7146 addendum (2026-12-14): Wise Owl's reading of GR30's "changed" is recorded in the conformance statement

Review lead R1-1 on suite85-case-environment: the pin `w85_pb7146_pin_mcs_scheduled_terminal_locked` expects a RECEIVE to
succeed again (status 00) once the program moves the fixed terminal name back into data-name-3. §1985:XIV.2.2.4 GR30
says only "If this content is changed, the execution of any statement referencing cd-name-1 is unsuccessful"; it does not
say whether a restored content still counts as changed. The runtime compares the content with the fixed name at each
statement (`MessageControlSession.LockedTerminalChanged`), so a restored terminal succeeds. That choice was in the code
and the pin, but not in the published conformance statement (CLAUDE.md rule 1).

`docs/conformance/3.3/index.md`, the row "A program scheduled by the MCS", now states it and names the pin. No code or
test changes.
