      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-6-2
      *> rules: [2014-SR-13.18.40.2-6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR6 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3518.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N CONSTANT AS 333.
       01  A PIC
       X(N)XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       01  L PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH(A) TO L.
           DISPLAY L.
           STOP RUN.
