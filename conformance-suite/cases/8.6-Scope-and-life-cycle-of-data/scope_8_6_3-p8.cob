      *>--- conformance-case
      *> id: scope_8_6_3-p8
      *> rules: [GR-8.6.4-p6, GR-8.6.4-p8, GR-8.6.4-p9]
      *> accept: {from: 2023}
      *> source-format: fixed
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
       OBJECT.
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
       END OBJECT.
       END CLASS CTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPX3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE CTR.
       01 B USAGE OBJECT REFERENCE CTR.
       01 V PIC 9.
       01  V-E PIC X.
       PROCEDURE DIVISION.
           INVOKE CTR "New" RETURNING A
           INVOKE CTR "New" RETURNING B
           INVOKE A "BUMP" RETURNING V
           INVOKE A "BUMP" RETURNING V
           MOVE V TO V-E
           DISPLAY V-E
           INVOKE B "BUMP" RETURNING V
           MOVE V TO V-E
           DISPLAY V-E
           STOP RUN.
       END PROGRAM MAINPX3.
