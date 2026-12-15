## The 1985 coverage-point measure read figures and parse nodes wrongly: 214 owed points fall to 6

kb/Work PB7204, under PB7194. Account 2, 1985 content, harness and catalog only: no compiler file changed.

The four points branches (PB7196 to PB7199) wrote tests for the points they could and argued the rest unwritable: of the 326 owed,
208 could be credited by no legal program. Each argument was a fault of the measure. Merged, the four branches stood at 214
owed; this change leaves 6.

What was wrong, and what each fix is (each swept over all 253 formats of the catalog, comparing the catalog before and after so that
only the intended rows moved):

- **Alternatives stacked in one bracket read as a sequence.** `formats._alternatives` took rows that begin in different columns for
  one wrapped phrase, so the OCCURS bracket of the data description entry (§1985:VI.5.3.2, X.4.3.2), whose two OCCURS clauses each
  begin at the margin with their KEY and INDEXED phrases set in under them, read as a sequence: a tree no entry derives. A row at
  the leftmost row's margin now starts an alternative and a row set in from it continues the one above. The nine figures whose stack
  the old rule demoted were each looked at; the other seven read the same.
- **Two formats in one drawn box.** VI.5.3.2's 66 RENAMES and 88 VALUE formats were one tree. `points.split_formats` cuts a figure at
  its `Format n:` labels, closing the part before and opening the part after as boxes; it is the only figure of the catalog with two.
- **Figures whose drawing the reading cannot take**, read from the printed page (PDF pages 245, 661, 662, 684, 167, 387) into
  `formats.DECIDED_READINGS`, each held to its drawing's words by `agrees`: the communication description entry's three formats (the
  clauses or the series of data-names that replaces them, §1985:XIV.2.2.4 GR2; INDEXED BY under TABLE OCCURS), SEND format 2 (WITH
  identifier-2 and WITH ESI one brace), SPECIAL-NAMES (implementor-name-1 before each row of its brace; the ALPHABET brace),
  subscripting (the brace fused with its parentheses, so ALL and an offset had to follow the closing parenthesis) and RECORD
  DELIMITER (the brace's point drawn a column off, read as two literal parentheses). The catalog was searched for every tree that
  holds a literal parenthesis: the others are the intrinsic functions' `FUNCTION name (arguments)` and the function, reference-modification and
  qualification rows IV.4.3.8.3.2 to IV.4.3.8.5.2, which print their parentheses.
- **`coverage.py` read the wrong node.** `nestedProgram` was no operand of `source-program` (a contained program credited nothing);
  VI.5.10.2 and VI.5.5.2 print the head of a data description entry, which no clause node holds, so they are frames of the entry
  matched on its head (`ENTRY_PREFIX`); IV.4.3.8.4.2's FUNCTION arm arrives as a `functionCall`; a reference modifier is five parse
  tokens and one catalog operand (the parenthesized run that holds a colon); a communication description entry drops the record
  entries after its period.
- **`reachable.py` accepted text that is not COBOL.** Its witness is built from the tree, so a tree that read two OCCURS clauses as a
  sequence still had a "reachable" point. The matcher's check stays as `unearnable`, necessary and not enough; a point no test credits
  now needs a witness program (the witness text as source, in the shell its row's frame needs) that the built `cobol` parses and the
  matcher credits at that point, run by `coverage.py --record` and `--verify`, naming each point that fails. Rows whose points no
  portable program can earn are listed in `reachable.ARGUED` with their rule and stay owed. Run over the whole catalog
  (`reachable.py --prove`), the witnesses show 2104 points still in frames with no shell and 54 whose shortest text is not legal.
- **`measurements.py verify` (PB7195) had no caller.** The nightly now runs `generate.py`, `run.py --compiler wiseowl --editions 85` and
  `verify`, beside `coverage.py --verify`.

The points term by slice, 214 after the four branches merged to 6 after: PB7028 17 to 0, PB7029 71 to 0, PB7030 3 to 3, PB7031 3 to 0,
PB7033 42 to 3, PB7035 78 to 0. The 6 are ENTER (3, §1985:VI.6.12.3 SR1) and COPY ... OF/IN library-name (3, §1985:XII.2.3 SR1),
argued in `reachable.ARGUED`. The catalog's digest moved, so all 2,899 points records were rewritten (`coverage.py --edition 85 --record`).
Self-tests added: formats 13 to 17, points 11 and 12, coverage 15 and 30 to 34.
