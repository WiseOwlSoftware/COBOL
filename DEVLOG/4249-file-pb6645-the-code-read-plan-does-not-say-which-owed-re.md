## Entry 4249 — 2026-12-01 14:38 PST — File PB6645: the code-read plan does not say which owed re-reads a re-site settles

PB6614 landed the digest-checked re-site of a stored code read after a pure move. Two leads from its report are filed.
kb/Work PB6645 (process-only, MINOR): `code_reads.py plan` prints only the moved reason for an owed re-read, while
`resite_options` already computes which entries have a unique new site; the fix is to print that answer. An addendum
beside PB6510, `kb/Work/PB6510/2026-12-01-pure-moves-resiteable.md`: a group whose moves are all pure moves is plannable
for a plain implementer, and only moves that need a real re-read are held or routed. PB6646 was reserved for a second
mechanism and is unused: the lead is one mechanism.

