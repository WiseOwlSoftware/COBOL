      *>--- conformance-case
      *> id: 2014-GR-14_9_45_3-3
      *> rules: [2014-GR-14.9.45.3-3, 2014-FMT-14.9.45.1,
      *>    2002-GR-14.8.45.3-3, GR-14.9.49.4-3, 2014-GR-14.9.45.3-1,
      *>    2014-SR-14.9.45.2-14, SR-14.9.49.3-14,
      *>    2002-SR-14.8.45.2-14, 2002-GR-14.8.45.3-1,
      *>    2002-FMT-14.8.45.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.45.3 GR3 (USE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-AT-END CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "t1.dat".
           SELECT F2 ASSIGN TO "t2.dat".
           SELECT F3 ASSIGN TO "t3.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       FD F2.
       01 R2 PIC X(3).
       FD F3.
       01 R3 PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-F SECTION.
           USE AFTER EC EC-I-O.
       D-F-P.
           DISPLAY "TIER-F".
       D-E SECTION.
           USE AFTER EC EC-I-O-AT-END.
       D-E-P.
           DISPLAY "TIER-E".
       D-D SECTION.
           USE AFTER EC EC-I-O FILE F1.
       D-D-P.
           DISPLAY "TIER-D".
       D-C SECTION.
           USE AFTER EC EC-I-O-AT-END FILE F1.
       D-C-P.
           DISPLAY "TIER-C".
       D-C2 SECTION.
           USE AFTER EC EC-I-O-AT-END FILE F2.
       D-C2-P.
           DISPLAY "TIER-C-F2".
       D-A SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       D-A-P.
           DISPLAY "TIER-A".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3
           CLOSE F1 F2 F3
           OPEN INPUT F1 F2 F3
           READ F1
           DISPLAY "AFTER-F1"
           READ F2
           DISPLAY "AFTER-F2"
           READ F3
           DISPLAY "AFTER-F3"
           CLOSE F1 F2 F3
           STOP RUN.
