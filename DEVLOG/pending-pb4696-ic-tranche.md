## PB4696 crosswalk: the Inter-Program Communication module adjudicated

The 92 open IC units of 22 programs were read as the tenth step's region with chapter X's statements (CALL, CANCEL, EXIT PROGRAM,
sequential I-O in a callee) and mapped to rows: the callee's USING, Linkage, initial-state, COMMON/INITIAL, nesting, EXTERNAL and
GLOBAL rows follow its statements. Fixes found on the way: contained programs inherit ancestors' GLOBAL files, a paragraph numbered
0 does not split a run, and `Catalog.under` drops X.2.3's FMT/GR rows so the union is read. An independent refuter checked 92, 0
refuted; swap, drop and flip controls refuted 92 of 92 each. Crosswalk: 5358 to 5356 owed, mapped 3039 to 3131. `--build` keeps all
entries, `--check` GREEN. Addendum: kb/Work/PB4696/2026-12-11-ic-tranche.md.
