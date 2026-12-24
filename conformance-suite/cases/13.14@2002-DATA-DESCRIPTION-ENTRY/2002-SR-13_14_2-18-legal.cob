      *>--- conformance-case
      *> id: 2002-SR-13_14_2-18-legal
      *> rules: [2002-SR-13.14.2-18, 2014-SR-13.16.2-20,
      *>    2014-FMT-13.18.33.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR18 (Data description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  WS-FLAG         PIC 9 VALUE 1.
       01  WS-REC.
           05  WS-NAME     PIC X(5) VALUE "ALPHA"
                           PRESENT WHEN WS-FLAG = 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NAME
           STOP RUN.
