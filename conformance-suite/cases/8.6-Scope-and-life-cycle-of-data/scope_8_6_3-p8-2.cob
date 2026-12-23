      *>--- conformance-case
      *> id: scope_8_6_3-p8-2
      *> rules: [GR-8.6.4-p6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.6.3 (Scope and life cycle of data). An output test:
      *> the DISPLAY lines of its .out are what the scope and
      *> persistence rules require of this program.
       IDENTIFICATION DIVISION.
       CLASS-ID. CTR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO N
           MOVE N TO R.
       END METHOD BUMP.
       END FACTORY.
       END CLASS CTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPX3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9.
       PROCEDURE DIVISION.
           INVOKE CTR "BUMP" RETURNING V
           INVOKE CTR "BUMP" RETURNING V
           DISPLAY V
           INVOKE CTR "BUMP" RETURNING V
           DISPLAY V
           STOP RUN.
       END PROGRAM MAINPX3.
