      *>--- conformance-case
      *> id: method-name-in-a-move-statement-control
      *> rules: [2002-SR-8.4.5.4-p1, 2014-SR-8.4.5.4-p1, SR-8.4.6.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of method-name-in-a-move-statement: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC X(5).
       PROCEDURE DIVISION RETURNING LS-R.
           MOVE "HELLO" TO LS-R.
       END METHOD GREET.
       IDENTIFICATION DIVISION.
       METHOD-ID. OTHERM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC X(5).
       PROCEDURE DIVISION RETURNING LS-R.
           MOVE "GREET" TO LS-R.
       END METHOD OTHERM.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNMOVE-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE GREETER "OTHERM" RETURNING W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM MNMOVE-C.
