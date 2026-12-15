## Entry 4780 — 2026-12-14 23:11 PST — COBOL-85 suite: 50 portable-form rows witnessed, COBOL2645 records its 1985 rules

PB7142 withdrew the 85 tests whose GnuCOBOL cause is non-portable-test and left 154 rows without a portable witness. An
adjudicator and a refuter ruled 52 of them PORTABLE-FORM; this change writes the tests (PB7175, batches B1 to B6).

Communication statements are compiled and never run (ACCEPT MESSAGE COUNT, PURGE, and the phrases of SEND, RECEIVE, DISABLE and
ENABLE); the CD declarations run with no message statement (the GR6 and GR28 tests keep only the spaces lines, the nested
programs test loses its SEND); the debug forms are switch-independent; DESTINATION COUNT 0 on a SEND and a PURGE shows status 30
(§1985:XIV.2.2.4 GR17), the one outcome fixed before any queue is consulted. `FROM FUNCTION` belongs to the Intrinsic Function
module, not the 1985 base text, so SR6 has a test of its own. The LINAGE-COUNTER tests display the counter instead of reading the
print file back; the stop test drops its debugging section; the ASSIGN rows are named in the all-organizations test and six
refusals; the record-size rules have an in-range test with no read-back of a variable-length GIVING file.

The re-probe found COBOL2645 failing the PB5993 net for a relative or indexed file: its descriptor recorded only the sequential
file's rule. It lists the relative, indexed and report rules now, and a report file's refusal cites §1985:XIII.2.3.3 SR3.

Two rows stay owed: GR-VI.4.4.4-7 and -8. The tests the adjudicator named still carry `portable: unverified` and the lint refuses
each once the mark is off (a nonnumeric SORT key or a THRU range under a partial ALPHABET reads places the program does not fix).

`suite_status.py --edition 85`: rows 152 to 102, NIST 747 to 724, second compiler 4 to 0 unclassified. 30 conformance tests pass
in-process. Re-recorded: the GnuCOBOL measurements and baselines of the tests touched, the status readings, the points.

