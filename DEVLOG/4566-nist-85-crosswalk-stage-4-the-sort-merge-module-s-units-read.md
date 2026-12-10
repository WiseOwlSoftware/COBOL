## Entry 4566 — 2026-12-09 04:20 PST — NIST-85 crosswalk Stage 4: the Sort-Merge module's units read through the statement they check

kb/Work PB4696 (design `DESIGN-conformance-suite.md` §6.3), wave 20262414 group A. The group named ten notes; nine (PB4683,
PB4685, PB4686, PB4687, PB4689, PB4690, PB4691, PB4692, PB4697) wait on PB4696 directly or through it, so the work is PB4696's
next tranche: the ST programs, the largest module whose programs set no ANSI-REFERENCE for the mechanical map to read.

**Re-probe.** `python conformance-suite/harness/crosswalk.py` on main 549af1b9fa: `5734 of 6931 ISO-language units owed (7101
units in 459 programs: mapped 2038, ambiguous 2454, unmapped 2432, excluded 177; 7 unenumerated sites)`; ST held 313 open units
(266 with no reference), and `--check` was GREEN.

**The reading.** Each ST unit checks the records one SORT or MERGE statement made available; the statement is found from the
source (the unit's PAR-NAME move in its output procedure, a READ of its GIVING file or RETURN of its sort file in the window or a
paragraph the window PERFORMs, the program's one sort, or the GIVING sort of the chain program before a follower that sorts
nothing), and the unit maps to the rules that statement as written invokes: the format, the general rules every execution applies
(SORT GR2, GR5, GR6; MERGE GR1, GR3, GR4, GR5, GR7), the rules its phrases select (§1985:XI.4.4.4, XI.4.1.4), the RELEASE and
RETURN statements of its procedures by phrase (§1985:XI.4.2.4, XI.4.3.4), a SAME RECORD/SORT/SORT-MERGE AREA clause naming its sort
file (§1985:XI.2.5.4), and any chapter XI row the unit's own reference names. 22 units are `ccvs-scaffolding`: a file build whose
one check is the program's own counter (or no check), and the USE AFTER ERROR/EXCEPTION declarative that reports any I-O error.

**What the self-review found** (before applying): the first scaffolding test justified exclusions with CCVS's own `ERROR-COUNTER`
(any IF and any ADD in the window from the program's start), so it now reads only the last IF before the unit's move and a counter
the window itself steps; the first SAME-clause reader required the word AREA and let one clause run into the next, so ST135A's
`SAME SORT SORTFILE-2E ...` (AREA omitted) was missed and its sort file credited to the SAME RECORD AREA before it: the refuter
caught the difference (9 units), and both readers now take AREA and FOR as optional and end a clause at the next SAME. The
refuter's first tie check accepted a proposal naming only one of a chain unit's two statements; it now requires every PAR-NAME
move of the unit to be tied to a claimed statement.

**Refuter.** A second extraction sharing no code with the adjudicator: 313 checked, 0 refuted; controls 313 of 313 refuted twice
(rows swapped for another statement's; another program's statement with its own rows).

**Result.** `crosswalk.py --check`: `=== CROSSWALK 85: GREEN: 0 problem(s) over 459 programs ===`; `--build`: `1388 adjudicated
entries kept verbatim, 0 conflict(s)`; `crosswalk.py`: `5632 of 6909 ISO-language units owed (... mapped 2329, ambiguous 2407,
unmapped 2166, excluded 199 ...)`. 32 `tests/nist/crosswalk/ST*.json` files change; no harness code changes. PB4696 stays open
(4,573 open units, the `nist:` refs and the NIST axis); no inventory row changes. A lead filed in the addendum: a chain file is read
as one program, so a follower's units are listed twice and a chain unit joins two programs' tests.

