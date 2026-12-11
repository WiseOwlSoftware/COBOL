## Entry 4661 — 2026-12-11 02:22 PST — PB4696 Stage 4, eleventh step: the Nucleus module, part 2

The 916 open units of the Nucleus programs NC2xx, NC3xx and NC4xx (39 programs; 906 paragraph units and the 10 OBSOLETE flags of
NC302M and NC303M) are dispositioned in `tests/nist/crosswalk/`: 903 to `rows`, 13 `excluded` (`ccvs-scaffolding`). Re-probe at
a6f8ab5f8b: `=== CROSSWALK 85: 5358 of 6669 ISO-language units owed (... mapped 3039, ambiguous 2210, unmapped 1414, excluded 233 ...) ===`;
after: `5203 of 6656 (... mapped 3942, ambiguous 1455, unmapped 1253, excluded 246 ...)`, `--build` 3,071 adjudicated entries kept
verbatim, 0 conflicts, `--check` GREEN.

Mechanism: the words-agree region (window, test group, run of units sharing prefix and the first 8 FEATURE characters), statement
claims by the reference's rules else the whole section, concept claims gated on presence in the region; a failed gate held the
unit until the reading was settled (none is held). Findings: chapter IV has chapter VI's shift (NIST's 4.3.8.3 reference
modification is the held 4.3.8.4, the 1989 amendment having inserted Function-Identifier), handled in the adjudicator without
touching `crosswalk.py`; four references read by hand (`VI-16 4.5.4 GR5/7`, `IV-21 & II-15 4.4.2`, `VI-121 6.21.6`, `VI-943`); one
stale FEATURE (NC250A IF-TEST-124); 22 reported-nowhere units that the program does check keep rows; 13 exclusions (two table
prints, 11 NOT USED reserved numbers). The branch review (R1-1) found six NOT USED numbers mapped to rows: the last number of a
NOT USED run had a window running on into the next test's code, and the refuter shared that reading. `crosswalk.py` now excludes
a unit every one of whose `PAR-NAME` moves is a NOT USED line, mechanically, and `--check` refuses any other disposition of one.

Refuter (second extraction, shares no code): 916 checked, 0 refuted after aligning its section-rows rule with `Catalog.under`;
controls swap 916 of 916, drop 909 of 909, flip 916 of 916. Addendum `kb/Work/PB4696/2026-12-11-nc2-tranche.md`; design §6.3 "Nucleus,
part 2". PB4696 stays open: 2,708 units remain (NC1xx 1,484, IX, SG, DB, IC, OB).

