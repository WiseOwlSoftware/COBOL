      *>--- conformance-case
      *> id: invoke-second-argument-by-value-control
      *> rules: [2002-SR-14.8.22.2-5, 2014-SR-14.9.22.2-5,
      *>    SR-14.9.23.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of invoke-second-argument-by-value: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVARG2L.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 9(4).
       01 P2 PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE P1 P2.
           IF P1 = 42 AND P2 = 43 DISPLAY "42 AND 43" END-IF.
       END METHOD M1.
       END FACTORY.
       END CLASS INVARG2L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVARG2C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVARG2L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 42.
       01 Y PIC 9(4) VALUE 43.
       PROCEDURE DIVISION.
           INVOKE INVARG2L "M1" USING BY REFERENCE X BY REFERENCE Y.
           STOP RUN.
       END PROGRAM INVARG2C.
