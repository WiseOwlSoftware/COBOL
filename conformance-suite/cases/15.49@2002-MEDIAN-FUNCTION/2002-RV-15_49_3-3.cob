      *>--- conformance-case
      *> id: 2002-RV-15_49_3-3
      *> rules: [2002-RV-15.49.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.49.3 RV3 (MEDIAN function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MEDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC S9(3) VALUE 10.
       01 A2 PIC S9(3) VALUE -20.
       01 A3 PIC S9(3) VALUE 3.
       01 B1 PIC 9(3) VALUE 100.
       01 B2 PIC 9(3) VALUE 9.
       01 B3 PIC 9(3) VALUE 25.
       01 B4 PIC 9(3) VALUE 7.
       01 B5 PIC 9(3) VALUE 50.
       01 R  PIC -9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MEDIAN(A1 A2 A3) TO R
           DISPLAY R
           MOVE FUNCTION MEDIAN(B1 B2 B3 B4 B5) TO R
           DISPLAY R
           STOP RUN.
