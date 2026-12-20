      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-9
      *> rules: [2002-SR-13.16.36.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR9 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCNEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TROW OCCURS 2 TIMES.
             10 TCOLM OCCURS 3 TIMES.
                15 TCELL PIC 9.
       01  TCELL-E1 PIC X.
       01  TCELL-E2 PIC X.
       01  TCELL-E3 PIC X.
       PROCEDURE DIVISION.
           MOVE ZERO TO TBL
           MOVE 5 TO TCELL (2, 3)
           MOVE 7 TO TCELL (1, 1)
           MOVE TCELL (2, 3) TO TCELL-E1
           MOVE TCELL (1, 1) TO TCELL-E2
           DISPLAY TCELL-E1 TCELL-E2
           MOVE TCELL (1, 2) TO TCELL-E3
           DISPLAY TCELL-E3
           STOP RUN.
