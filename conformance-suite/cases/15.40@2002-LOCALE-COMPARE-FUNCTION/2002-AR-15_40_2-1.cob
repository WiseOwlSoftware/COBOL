      *>--- conformance-case
      *> id: 2002-AR-15_40_2-1
      *> rules: [2002-AR-15.40.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.40.2 AR1 (LOCALE-COMPARE function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(5) VALUE "ABCDE".
       01 A2 PIC X(5) VALUE "ABCDE".
       01 B1 PIC A(3) VALUE "XYZ".
       01 B2 PIC A(3) VALUE "XYZ".
       01 R  PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-COMPARE(A1 A2) TO R
           DISPLAY "AN:" R
           MOVE FUNCTION LOCALE-COMPARE(B1 B2) TO R
           DISPLAY "A:" R
           STOP RUN.
