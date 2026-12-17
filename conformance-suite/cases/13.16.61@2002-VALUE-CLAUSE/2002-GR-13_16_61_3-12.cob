      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-12
      *> rules: [2002-GR-13.16.61.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR12 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 R OCCURS 2 TIMES.
             10 E PIC X OCCURS 3 TIMES
                VALUES ARE "A" "B" "C" "D" "E" FROM (1 2).
       PROCEDURE DIVISION.
           DISPLAY E (1 2) E (1 3) E (2 1) E (2 2) E (2 3)
           STOP RUN.
