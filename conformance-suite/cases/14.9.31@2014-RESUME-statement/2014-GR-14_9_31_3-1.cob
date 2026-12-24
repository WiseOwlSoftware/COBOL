      *>--- conformance-case
      *> id: 2014-GR-14_9_31_3-1
      *> rules: [2014-GR-14.9.31.3-1]
      *> accept: [2014]
      *> requires: [2014-A.4.10, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.31.3 GR1 (RESUME statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1RG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "GR1RG.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRF REPORT IS R1.
       REPORT SECTION.
       RD R1.
       01 DET TYPE DETAIL.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       DECLARATIVES.
       G SECTION.
           USE GLOBAL BEFORE REPORTING DET.
       G1.
           DISPLAY "G-START"
           PERFORM D
           DISPLAY "G-END".
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D1.
           DISPLAY "D-START"
           RESUME AT NEXT STATEMENT
           DISPLAY "D-END".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRF
           INITIATE R1
           GENERATE DET
           TERMINATE R1
           CLOSE PRF
           DISPLAY "MAIN-END"
           STOP RUN.
