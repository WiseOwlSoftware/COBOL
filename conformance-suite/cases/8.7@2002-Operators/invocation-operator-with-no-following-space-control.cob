      *>--- conformance-case
      *> id: invocation-operator-with-no-following-space-control
      *> rules: [SR-8.7.4-p1, 2002-SR-8.7.4-p1, 2014-SR-8.7.4-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> invocation-operator-with-no-following-space:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVOPC.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE "OK" TO R.
       END METHOD GETV.
       END FACTORY.
       END CLASS INVOPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVOPP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVOPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(2).
       PROCEDURE DIVISION.
           MOVE INVOPC :: "GETV" TO X
           DISPLAY X
           STOP RUN.
       END PROGRAM INVOPP.
