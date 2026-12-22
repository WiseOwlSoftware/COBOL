      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-26
      *> rules: [2014-SR-13.18.63.2-26]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.2 SR26 (VALUE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4326A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NREV FOR NATIONAL IS N"CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N VALUE N"B".
          88 C VALUE N"C" THRU N"A" IN NREV.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C DISPLAY "IN" ELSE DISPLAY "OUT" END-IF
           STOP RUN.
