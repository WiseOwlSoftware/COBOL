      *>--- conformance-case
      *> id: SR-14_9_23_3-22
      *> rules: [SR-14.9.23.3-22]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR22 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD TWICE.
       END FACTORY.
       END CLASS CALC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 21.
       01 Y PIC 9(4) VALUE 0.
       01  Y-E PIC ZZZ9.
       01  X-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE Y TO Y-E
           DISPLAY Y-E
           INVOKE CALC "TWICE" USING X RETURNING Y
           MOVE Y TO Y-E
           DISPLAY Y-E
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
       END PROGRAM MAINPROG.
