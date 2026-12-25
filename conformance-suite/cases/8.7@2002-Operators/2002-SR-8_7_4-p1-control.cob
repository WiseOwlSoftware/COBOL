      *>--- conformance-case
      *> id: 2002-SR-8_7_4-p1-control
      *> rules: [2002-SR-8.7.4-p1, 2014-SR-8.7.4-p1, SR-8.7.4-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_7_4-p1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R.
       END METHOD GETV.
       END FACTORY.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(2).
       PROCEDURE DIVISION.
           MOVE C1 :: "GETV" TO X
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM P1.
