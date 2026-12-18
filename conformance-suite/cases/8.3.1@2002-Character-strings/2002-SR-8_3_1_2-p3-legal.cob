      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2-p3-legal
      *> rules: [2002-SR-8.3.1.2-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2 p3 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXDIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(8) USAGE DISPLAY.
       01 B2 PIC 1(8) USAGE DISPLAY.
       01 B3 PIC 1(8) USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE BX"A5" TO B1
           DISPLAY B1
           MOVE BX"3C" TO B2
           DISPLAY B2
           MOVE BX"E9" TO B3
           DISPLAY B3
           STOP RUN.
