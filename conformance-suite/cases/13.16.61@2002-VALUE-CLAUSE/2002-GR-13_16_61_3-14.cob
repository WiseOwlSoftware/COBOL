      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-14
      *> rules: [2002-GR-13.16.61.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR14 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. VALTO.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  T.
000600     05  E PIC X OCCURS 4 TIMES
000700         VALUE "B" "C" "D" FROM (2).
000800 PROCEDURE DIVISION.
000900     DISPLAY E (2) E (3) E (4)
001000     STOP RUN.
