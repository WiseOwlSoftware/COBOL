## The 1985 suite's last six coverage points

The refuter ruled on the six points the 1985 suite still owed. COPY ... OF/IN library-name was ruled portable: §1985:XII.2.3 SR1 says when a
text-name is qualified, not what a library-name means, the Implementor-Defined Language Element List has no COPY item, and supplying a
library is an external specification (§1985:I.1.5.2.4) on the footing of the default library. A test header now declares named libraries,
`libraries: {ALTLIB: [MSGTXT.cpy]}`; each text lies in a folder of the library's name beside the test and is also a `files` entry, so the manifest,
`run.py` and the in-process runner stage it as before, and both WiseOwl (`COPY t OF lib` resolves in the folder `lib`) and GnuCOBOL 3.2.0
(`cobc -I .`, measured under WSL) map a library to that folder. The generator refuses a COPY whose OF or IN names a library the test does not
declare, whose text the library does not hold, and an unqualified COPY of a text only a library holds. Every reader of a copied text (the
declared-file refusal, the expansion behind `words`, the run-time expectation check and the portability lint, the nested-COPY walk, and
`reformat.py`) finds it through one predicate, `CopyStatement.names`, so a COPY of the second library's text of a shared name is linted as
that library's text, not the first's. The portable test
`1985-FMT-XII_2_2-named-libraries` holds two libraries each with a text named ALTMSG, each copied with OF and with IN; it passes on WiseOwl
(run.py and the in-process runner) and GnuCOBOL, and credits the three points. XII.2.2 left `reachable.ARGUED`, and the README and design rule that
confined library folders to `wiseowl/` is corrected.

The ENTER points were ruled UPHELD on §1985:I.1.5.2.5.5 (an implementation may omit ENTER), with SR3 the weak leg. An argued point used to stay
owed for ever, so the line could never reach COMPLETE. The refuter's three records are now stored in `conformance-suite/argued-refutations/`;
`reachable.upheld` excludes a point from the owed count only when its record is UPHELD and cites the rule `ARGUED` names, and fails loudly on a
record that no longer applies. The status line prints `points 0 owed (3 argued, upheld)`. Points went from 6 to 0.

Validation: `suite_status.py --edition 85`, `generate.py --check` and `--self-test`, `coverage.py --edition 85 --record` then `--check`,
`crosswalk.py --check`, the harness self-tests (generate, cobol_source, coverage, suite_status, suite_slices, points), the new test through the
in-process runner and on GnuCOBOL. Re-recorded: the new test's points record, GnuCOBOL baseline and measurement; no other file.
