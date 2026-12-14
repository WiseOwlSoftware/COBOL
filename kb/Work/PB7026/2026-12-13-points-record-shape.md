## 2026-12-13 - the Sites' points-inputs.json is gone: the re-record writes each test's own record

`conformance-suite/wiseowl/points-inputs.json` is deleted (kb/Work PB7083). What it held, each test's text digest beside
the catalog's and the reading's, is in each test's own record: `conformance-suite/wiseowl/points/<test id>.json` holds
`{"85": {"points", "text", "catalog", "reading"}}`, and `coverage.py --edition 85 --check` (the POINTS RECORD 85 audit)
compares each with what it was measured from. A slice writes only the records of the tests it adds or edits, so two
slices recording different tests write different files.

So this note's re-record writes `conformance-suite/wiseowl/points/**`, which its Sites already name whole; the Sites'
`conformance-suite/wiseowl/points-inputs.json` names nothing. Before the re-record, after merging main, when git names
`conformance-suite/wiseowl/points-inputs.json` (a modify/delete conflict: the branch edited the old file), `git rm` it;
then `dotnet build WiseOwl.Cobol.sln`, `python conformance-suite/harness/coverage.py --edition 85 --record` (it rewrites
every record whole, a conflicted one included), `git add conformance-suite/wiseowl/points`, and `python
conformance-suite/harness/coverage.py --edition 85 --check` reads CURRENT. A record still in the old shape (points
alone) is refused by that audit, by name. Nothing re-records or edits `points-inputs.json` again.
