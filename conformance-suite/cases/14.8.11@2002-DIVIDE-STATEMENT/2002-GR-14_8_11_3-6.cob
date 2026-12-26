      *>--- conformance-case
      *> id: 2002-GR-14_8_11_3-6
      *> rules: [2002-GR-14.8.11.3-6, 2014-GR-14.9.11.3-6,
      *>    GR-14.9.12.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.11.3 GR6 (DIVIDE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVREM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 9 VALUE 1.
       01 TBL.
          05 T PIC 9 OCCURS 5 TIMES.
       01  Q-E PIC X.
       01  T-E1 PIC X.
       01  T-E2 PIC X.
       PROCEDURE DIVISION.
           MOVE ZEROS TO TBL.
           DIVIDE 7 INTO 23 GIVING Q REMAINDER T (Q).
           MOVE Q TO Q-E
           DISPLAY "Q=" Q-E.
           MOVE T (1) TO T-E1
           DISPLAY "T1=" T-E1.
           MOVE T (3) TO T-E2
           DISPLAY "T3=" T-E2.
           STOP RUN.
