      *>--- conformance-case
      *> id: l1c05-oo-returning-absent-in-impl-control
      *> rules: [GR-9.3.8.2.3-4, 2014-GR-9.3.8.1.2-4,
      *>    2002-GR-9.3.7.1.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c05-oo-returning-absent-in-impl: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05PI.
       PROCEDURE DIVISION.
       METHOD-ID. ADDV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-V RETURNING LK-R.
       END METHOD ADDV.
       END INTERFACE L1C05PI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05PC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C05PI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05PI.
       PROCEDURE DIVISION.
       METHOD-ID. ADDV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-V RETURNING LK-R.
       MAIN.
           CONTINUE.
       END METHOD ADDV.
       END OBJECT.
       END CLASS L1C05PC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05PCM.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM L1C05PCM.
