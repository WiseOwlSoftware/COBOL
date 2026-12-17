      *>--- conformance-case
      *> id: 2002-SR-7_1_1_3-p1
      *> rules: [2002-SR-7.1.1.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.1.3 p1 (Text manipulation elements). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTEXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       REPLACE ==NOISE-WORD== BY ====
               ==SHOW-IT== BY ==DISPLAY WS-A==.
           NOISE-WORD
           SHOW-IT
           DISPLAY "DONE"
           STOP RUN.
