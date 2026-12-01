## 2026-12-01 - a pure move no longer needs a re-read (PB6614 landed)

PB6614 landed a digest-checked re-site of a stored code read (`code_reads.py:resite`, `resite_options`): when a member
moved with its text unchanged, its read is re-pointed and no reader or refuter runs. The premise of this note, that moving
a group's members always needs a stored read redone and so an implementer cannot do it, holds only for moves that change
the member's text or remove it.

So the planner check this note asks for should split on the kind of move. A group whose moves are all pure moves (each
named member has exactly one new site with the text the read saw, as `resite_options` decides) is plannable for a plain
implementer: the implementer runs `code_reads.py resite` as part of the move. A group with a move that needs a real
re-read (text changed, member removed, or several members with the text) is held, or routed to the re-read lane as the Fix
above says. PB6645 makes `code_reads.py plan` report which owed reads are re-sitable, and the planner check can use the
same answer.
