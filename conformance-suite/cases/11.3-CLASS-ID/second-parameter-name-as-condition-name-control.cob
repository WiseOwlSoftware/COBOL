      *>--- conformance-case
      *> id: second-parameter-name-as-condition-name-control
      *> rules: [2002-GR-11.2.3-6, 2014-GR-11.3.3-6, GR-11.3.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of second-parameter-name-as-condition-name: the
      *> condition has a name of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPNMK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM SPNMK.
       IDENTIFICATION DIVISION.
       CLASS-ID. SPNCK USING P1 P2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1
           CLASS P2.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X.
          88 P3 VALUE "A".
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS SPNCK.
