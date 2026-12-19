      *>--- conformance-case
      *> id: SR-14_9_23_3-16
      *> rules: [SR-14.9.23.3-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR16 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. DOUBLER INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC S9(4).
       01 R PIC S9(4).
       PROCEDURE DIVISION USING BY VALUE N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD TWICE.
       END FACTORY.
       END CLASS DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DOUBLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES PIC S9(4).
       01 DISP PIC 9(4).
       01  DISP-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INVOKE DOUBLER "TWICE" USING BY VALUE 21 RETURNING RES
           MOVE RES TO DISP
           MOVE DISP TO DISP-E
           DISPLAY DISP-E
           STOP RUN.
       END PROGRAM MAINPROG.
