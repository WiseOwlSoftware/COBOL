      *>--- conformance-case
      *> id: 2014-SR-14_9_26_2-2-legal
      *> rules: [2014-SR-14.9.26.2-2]
      *> accept: [2014]
      *> requires: [2014-A.3-28]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.26.2 SR2 (OPEN statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d056r.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN EXTEND F.
           DISPLAY "OK".
           CLOSE F.
           STOP RUN.
