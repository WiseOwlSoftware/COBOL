## 2026-12-13 - a landing on main kept 36 records measured under the older reading, and the shared file read them current

Found while this branch merged `main` at 667fb5f7a2 (pull request 2775, the 1985 residue), which had itself merged pull
request 2774 (the 1985 matcher: every record re-measured, the catalog's points renumbered).

**What main holds.** `conformance-suite/wiseowl/points/` at 667fb5f7a2 has 2875 records. The 36 the residue branch added
(`w85_pb7024_*`) were written on that branch (673a25d93d) before it merged the matcher, and were not measured again after
the merge. `conformance-suite/wiseowl/points-inputs.json` there names one catalog (5bc21a0ff16a) and one reading
(788ae043255b) for all 2875 tests, so `coverage.py --edition 85 --check` reads CURRENT on main.

**What this branch's merge measured.** After the merge, `git rm` of the shared file and
`coverage.py --edition 85 --record` on a build of the merged tree (this branch changes no file under `src/`):
2875 tests measured. Compared with main's own files: the 2839 records the matcher's landing had measured are equal,
point for point, and their text digests equal main's; the 36 `w85_pb7024_*` records differ, every one (for
`w85_pb7024_binary_capacity` main holds 103 points and this build's parse credits 132; main's numbers past 2337 name
other points under the renumbered catalog). The same harness and the same compiler sources that reproduce 2839 of
main's records exactly do not reproduce these 36, so on main they are the older reading's measure, which
`coverage.py --verify` reports and `--check` cannot see.

**Why it is this note's.** It is the case the per-test record was built for: a record's inputs say what that record
was measured from, so a test recorded under an older catalog or reading and merged beside a newer one is refused by
name. With the shared file, the merge kept one catalog line and one reading line for every test. This branch's merge
re-recorded all 2875, so the records it lands are this build's measure.
