## Entry 4246 — 2026-12-01 13:36 PST — A pure move re-sites a stored code read instead of re-reading it

kb/Work PB6614 (account 1's report on PB6470, lead 2). A member that moves with its text unchanged still owed every stored 1985
code read that names it a reader and a refuter, because `code_read_landing.py` could only tell that a name stopped resolving.
PB6470 owed about 185 reads, PB6520 36, PB6502 15 (blocked twice, PB6510), PB6375 23.

Mechanism. `code_location.py`'s declaration parser now records the token span of each member (attribute lists in front of it
included); `CSharpSymbols.member_digest` digests those tokens, so comments, white space, indentation and line endings cannot
change it and any other change does. `code_reads.py resite` re-points a read's entry to the unique member of the files the change
touched with the text the read's pin saw (or to a `--to` the branch states, whose text must agree), refuses none or several, and
records `{from, to, digest}` in a `resited` list beside the held parts: the `imported` digests are untouched, `sited_entries` is the
one place the sited location is read (`moved_since`, `moved_by`, the plan and `edition_status.py` use the one resolver), and
`code_read_store.outcome` is unchanged. The change that records a re-site proves the move (the digest at the pin, at the new site
and in the record are one, and the old site no longer declares the member); after that `--check` and the landing check verify only
what depends on the record and the pin, and the new site is an ordinary location (branch review R1-1). The landing refusal now splits the moved rows into those a re-site
keeps (with the new site and the command) and those owed the re-read, each with why. Design: DESIGN-spec-conformance-review.md 10.6.1.

Re-probe: the 1985 store is unchanged (`code_reads.py --check` green, 78 reads owed a re-read as before; `edition_status.py
--edition 1985` unchanged). Self-tests `case_29` to `case_31`: a re-indented, re-commented, CRLF move re-sites and passes the
landing; one changed token, two equal members and a copy are refused; a forged digest, a foreign `from` and a recorded move to a
site that declares nothing are red; a later edit, a namesake and a removal after the re-site landed are not (a removal is owed a
re-read).

Also kb/Work PB6639 (found by this branch's gate): `standard_streams.py` turned its fixed 120 s `--help` probe limit into a finding,
so a loaded host starved `fuzz_batch.py --help` (0.7 s alone) and the self-test went RED; the probes have no time limit now
(the harness reports a hang as HANG, never RED).

