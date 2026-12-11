## Entry 4656 — 2026-12-11 00:05 PST — PB4696 crosswalk: the Inter-Program Communication module adjudicated; PB4696 crosswalk: the obsolete-element programs adjudicated

### PB4696 crosswalk: the Inter-Program Communication module adjudicated

The 92 open IC units of 22 programs were read as the tenth step's region with chapter X's statements (CALL, CANCEL, EXIT PROGRAM,
sequential I-O in a callee) and mapped to rows: the callee's USING, Linkage, initial-state, COMMON/INITIAL, nesting, EXTERNAL and
GLOBAL rows follow its statements. Fixes found on the way: contained programs inherit ancestors' GLOBAL files, a paragraph numbered
0 does not split a run, and `Catalog.under` drops X.2.3's FMT/GR rows so the union is read. An independent refuter checked 92, 0
refuted; swap, drop and flip controls refuted 92 of 92 each. Crosswalk: 5358 to 5356 owed, mapped 3039 to 3131. `--build` keeps all
entries, `--check` GREEN. Addendum: kb/Work/PB4696/2026-12-11-ic-tranche.md.

### PB4696 crosswalk: the obsolete-element programs adjudicated

The 51 open units of OBNC1M, OBNC2M (27) and OBSQ1A to OBSQ5A (24) were mapped to rows: the statements of each region (ALTER, GO TO
altered or unfinished, STOP, PERFORM, sequential I-O) with the Appendix C.1 rows of their obsolete element, comment-only units to
§1985:IV.7.2.4 and DATE-COMPILED to §1985:VI.3.4. A GO TO in a paragraph some ALTER names pulls in the ALTER rows. Independent
refuters: 51 checked, 0 refuted (the first OBNC run's 4 refutations were refuter defects, fixed); swap, drop and flip controls 100%.
The branch review added the 160-character literal row to STOP-TEST-GF-5. The bug that `Catalog.under` drops the rows beneath a locator is filed as PB7009.
Crosswalk: 5356 to 5354 owed, mapped 3131 to 3182. No open unit remains outside NC, IX, SG and DB. Addendum:
kb/Work/PB4696/2026-12-11-ob-tranche.md.

