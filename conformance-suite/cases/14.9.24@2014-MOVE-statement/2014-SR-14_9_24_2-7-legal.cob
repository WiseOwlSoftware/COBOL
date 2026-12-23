      *>--- conformance-case
      *> id: 2014-SR-14_9_24_2-7-legal
      *> rules: [2014-SR-14.9.24.2-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.24.2 SR7 (MOVE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS ONE-CHAR IS 50.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ONE-CHAR TO B.
           DISPLAY "[" B "]".
           STOP RUN.
