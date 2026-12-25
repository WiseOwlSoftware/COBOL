      *>--- conformance-case
      *> id: l1c09-factory-implements-nonconforming-method-control
      *> rules: [SR-11.4.3-2, GR-9.3.8.2.2-p1, 2014-GR-9.3.8.1.2-3,
      *>    2014-SR-11.4.2-2, 2002-SR-11.3.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c09-factory-implements-nonconforming-method:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09RK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C09WK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE L1C09WK "SPEAK" USING N.
           STOP RUN.
       END PROGRAM L1C09RK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C09OK.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
       END METHOD SPEAK.
       END INTERFACE L1C09OK.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C09WK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C09OK.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS L1C09OK.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "CONTROL".
       END METHOD SPEAK.
       END FACTORY.
       END CLASS L1C09WK.
