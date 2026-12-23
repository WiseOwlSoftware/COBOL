      *>--- conformance-case
      *> id: 2014-SR-13_18_33_2-2-legal
      *> rules: [2014-SR-13.18.33.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.33.2 SR2 (Level-number). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L2SD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "l2sd.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  S-REC PIC X(10).
       01  S-TWO.
           49  S-LOW PIC X(3).
           88  S-ON VALUE "Y  ".
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED"
           STOP RUN.
