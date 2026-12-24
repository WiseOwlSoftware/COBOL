      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-21
      *> rules: [2014-SR-13.18.63.2-21]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.2 SR21 (VALUE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18a by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4321B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS LOCALE LC
           LOCALE LC IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "C".
          88 C VALUE "M" THRU "B" IN AL.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C DISPLAY "IN" ELSE DISPLAY "OUT" END-IF
           STOP RUN.
