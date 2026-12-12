## Entry 4695 — 2026-12-11 21:24 PST — PB6176 examined: the PROGRAM-ID name still prints the 2002 stand-in

Account 1 examined PB6176 after its seventh attempt. Every attempt landed a part (PARTIAL). A probe on main @72ea5ef551 shows what
remains: at `--std 2002` the listing's page header and PROGRAMS map print the Reserved stand-in U+E1D4 for a PROGRAM-ID holding
U+10A0, because `BoundUnit.Name` is the comparison spelling. The addendum `kb/Work/PB6176/2026-12-12-examined.md` records
`examined_attempts: 7` and the retry: one small group that carries the PROGRAM-ID token's written spelling on `BoundUnit`.

