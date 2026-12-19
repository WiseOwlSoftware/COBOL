      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-11-legal
      *> rules: [2002-SR-8.4.2.2.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR11 (Function-identifier). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DBLPLUS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN  PIC 9(4).
       01 RES-OUT PIC 9(5).
       PROCEDURE DIVISION USING ARG-IN RETURNING RES-OUT.
           COMPUTE RES-OUT = ARG-IN * 2 + 1
           GOBACK.
       END FUNCTION DBLPLUS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DBLPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 1234.
       01 R PIC 9(5).
       01  R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DBLPLUS(N) TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
       END PROGRAM MAINPROG.
