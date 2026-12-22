      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-6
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
       PROGRAM-ID. CON31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-CONSTANT-NAME-OF-31-CHARS-XXX CONSTANT AS 3.
       01  A PIC
       X(A-CONSTANT-NAME-OF-31-CHARS-XXX)XXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "Z" TO A.
           DISPLAY "[" A "]".
           STOP RUN.
