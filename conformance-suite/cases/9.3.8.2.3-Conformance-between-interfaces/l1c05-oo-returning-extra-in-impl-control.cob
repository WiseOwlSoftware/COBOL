      *>--- conformance-case
      *> id: l1c05-oo-returning-extra-in-impl-control
      *> rules: [GR-9.3.8.2.3-4, 2014-GR-9.3.8.1.2-4,
      *>    2002-GR-9.3.7.1.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c05-oo-returning-extra-in-impl: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05QI.
       PROCEDURE DIVISION.
       METHOD-ID. ADDV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-V.
       END METHOD ADDV.
       END INTERFACE L1C05QI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05QC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C05QI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05QI.
       PROCEDURE DIVISION.
       METHOD-ID. ADDV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           CONTINUE.
       END METHOD ADDV.
       END OBJECT.
       END CLASS L1C05QC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05QCM.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM L1C05QCM.
