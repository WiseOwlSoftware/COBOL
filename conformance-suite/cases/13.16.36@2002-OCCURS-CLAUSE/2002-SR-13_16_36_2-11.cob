      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-11
      *> rules: [2002-SR-13.16.36.2-11]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR11 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCROCC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WTAB.
          05 WROW OCCURS 2 TIMES.
             10 WCELL OCCURS 3 TIMES PIC X(2).
       SCREEN SECTION.
       01 SCR.
          05 SROW OCCURS 2 TIMES LINE PLUS 1.
             10 SCELL OCCURS 3 TIMES COLUMN PLUS 2
                PIC X(2) FROM WCELL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO WCELL (1 1)
           MOVE "CD" TO WCELL (1 2)
           MOVE "EF" TO WCELL (1 3)
           MOVE "GH" TO WCELL (2 1)
           MOVE "IJ" TO WCELL (2 2)
           MOVE "KL" TO WCELL (2 3)
           DISPLAY WCELL (2 3)
           DISPLAY "TWO-DIMENSION SCREEN TABLE OK"
           STOP RUN.
