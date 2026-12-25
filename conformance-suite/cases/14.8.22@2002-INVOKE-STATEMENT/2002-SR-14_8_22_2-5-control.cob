      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-5-control
      *> rules: [2002-SR-14.8.22.2-5, 2014-SR-14.9.22.2-5,
      *>    SR-14.9.23.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-14_8_22_2-5:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE P1.
           DISPLAY "OK".
       END METHOD M1.
       END FACTORY.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 42.
       PROCEDURE DIVISION.
           INVOKE C1 "M1" USING BY REFERENCE X.
           STOP RUN.
       END PROGRAM P-C.
