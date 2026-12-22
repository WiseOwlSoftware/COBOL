      *>--- conformance-case
      *> id: 2014-SR-13_18_49_2-6
      *> rules: [2014-SR-13.18.49.2-6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.49.2 SR6 (SAME AS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SA6W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 W SAME AS O.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W = NULL DISPLAY "NULL".
           STOP RUN.
