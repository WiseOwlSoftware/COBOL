      *>--- conformance-case
      *> id: SR-14_9_23_3-20
      *> rules: [SR-14.9.23.3-20]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR20 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(3).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD TWICE.
       END FACTORY.
       END CLASS CALC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG PIC 9(3) VALUE 21.
       01 RES PIC 9(4) VALUE 9999.
       01  RES-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE RES TO RES-E
           DISPLAY RES-E
           INVOKE CALC "TWICE" USING ARG RETURNING RES
           MOVE RES TO RES-E
           DISPLAY RES-E
           STOP RUN.
       END PROGRAM MAINP.
