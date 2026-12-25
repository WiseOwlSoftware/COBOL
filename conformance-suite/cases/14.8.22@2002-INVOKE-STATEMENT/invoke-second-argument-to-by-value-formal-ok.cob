      *>--- conformance-case
      *> id: invoke-second-argument-to-by-value-formal-ok
      *> rules: [2002-SR-14.8.22.2-5, 2014-SR-14.9.22.2-5,
      *>    SR-14.9.23.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of invoke-second-argument-to-by-value-formal: each
      *> argument agrees with its formal parameter. 1 + 2 is 3.
       IDENTIFICATION DIVISION.
       CLASS-ID. IVSAK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 9(4).
       01 P2 PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE P1 BY VALUE P2.
       MAIN-PARA.
           ADD P2 TO P1.
       END METHOD M.
       END OBJECT.
       END CLASS IVSAK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IVSAP-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IVSAK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE IVSAK.
       01 N PIC 9(4) VALUE 1.
       01 K PIC 9(4) VALUE 2.
       01 N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE IVSAK "NEW" RETURNING O.
           INVOKE O "M" USING BY REFERENCE N BY VALUE K.
           MOVE N TO N-E.
           DISPLAY N-E.
           STOP RUN.
       END PROGRAM IVSAP-C.
