      *>--- conformance-case
      *> id: 2002-SR-13_14_2-16
      *> rules: [2002-SR-13.14.2-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR16 (Data description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ARGLEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG PIC X ANY LENGTH USAGE DISPLAY.
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING ARG RETURNING RES.
           MOVE FUNCTION LENGTH(ARG) TO RES
           GOBACK.
       END FUNCTION ARGLEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ARGLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W5 PIC X(5) VALUE "HELLO".
       01 W12 PIC X(12) VALUE "ABC".
       01 N PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION ARGLEN(W5) TO N
           MOVE N TO N-E
           DISPLAY N-E
           MOVE FUNCTION ARGLEN(W12) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
       END PROGRAM MAINP.
