      *>--- conformance-case
      *> id: 2002-GR-8_5_1_1-p3
      *> rules: [2002-GR-8.5.1.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.1 p3 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC X(3) VALUE "ABC".
          05 WS-B PIC 9(2) VALUE 12.
       LOCAL-STORAGE SECTION.
       01 LS-REC.
          05 LS-C PIC X(2) VALUE "XY".
          05 LS-D PIC X(1) VALUE "Z".
       PROCEDURE DIVISION.
           DISPLAY WS-REC
           DISPLAY LS-REC
           STOP RUN.
