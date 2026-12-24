      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-28-legal
      *> rules: [2014-SR-13.18.38.2-28]
      *> accept: [2014]
      *> requires: [2014-A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR28 (OCCURS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> control: FROM 0 TO 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 0 TO 1.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE C TO E.
           DISPLAY E.
           STOP RUN.
