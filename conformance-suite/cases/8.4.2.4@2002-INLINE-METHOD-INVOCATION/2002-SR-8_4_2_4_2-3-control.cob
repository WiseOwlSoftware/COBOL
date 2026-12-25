      *>--- conformance-case
      *> id: 2002-SR-8_4_2_4_2-3-control
      *> rules: [2002-SR-8.4.2.4.2-3, 2014-SR-8.4.2.4.2-3,
      *>    SR-8.4.3.4.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_2_4_2-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. CNT INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS CNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CNT.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           INVOKE CNT "NEW" RETURNING O
           MOVE O :: "GETVAL" TO N
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP-C.
