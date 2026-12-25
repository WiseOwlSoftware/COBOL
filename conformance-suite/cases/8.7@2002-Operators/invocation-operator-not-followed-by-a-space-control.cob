      *>--- conformance-case
      *> id: invocation-operator-not-followed-by-a-space-control
      *> rules: [SR-8.7.4-p1, 2002-SR-8.7.4-p1, 2014-SR-8.7.4-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of invocation-operator-not-followed-by-a-space: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. IOPC.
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
       END CLASS IOPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOPM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IOPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CN CONSTANT AS "GETV".
       01 X PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE IOPC :: CN TO X.
           DISPLAY X.
           STOP RUN.
       END PROGRAM IOPM-C.
