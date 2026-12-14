## Entry 4765 — 2026-12-14 12:12 PST — The conformance statement records when a scheduled program's changed terminal name stops counting as changed

kb/Work PB7146. Account 2, 1985 content.

A program the message control system schedules for a terminal must not change the terminal name in its input-output CD
(§1985:XIV.2.2.4 GR30). If it does, every statement referencing that CD fails. The standard does not say whether moving
the name back ends the failure. WiseOwl COBOL compares the content with the fixed name at each statement, so a statement
after the name is restored succeeds. The conformance pin `w85_pb7146_pin_mcs_scheduled_terminal_locked` already fixed
this behaviour. Its review noted that `docs/conformance/3.3` did not record the choice, and now it does.

