      *>--- conformance-case
      *> id: 2014-GR-14_9_45_3-2-2
      *> rules: [2014-GR-14.9.45.3-2]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.45.3 GR2 (USE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
      *> 2014:14.9.45.3 GR2: D1 was activated BEFORE D2 and has not
      *> returned; the OPEN in D2 would execute D1, not D2 itself.
       >>TURN EC-FLOW-USE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2-f1.dat" FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "g2-f2.dat" FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "D1 IN"
           OPEN INPUT F2
           DISPLAY "D1 OUT".
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       D2-P.
           DISPLAY "D2 IN"
           OPEN INPUT F1
           DISPLAY "D2 OUT".
       DF SECTION.
           USE AFTER EC EC-FLOW-USE.
       DF-P.
           DISPLAY "FLOW " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MM SECTION.
       M1.
           OPEN INPUT F1
           DISPLAY "AFTER " S1 S2
           STOP RUN.
