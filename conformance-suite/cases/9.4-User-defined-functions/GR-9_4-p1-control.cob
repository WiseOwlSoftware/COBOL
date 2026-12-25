      *>--- conformance-case
      *> id: GR-9_4-p1-control
      *> rules: [GR-9.4-p1, 2014-GR-9.4-p1, 2002-GR-9.4-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of GR-9_4-p1: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FIRSTVK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING P RETURNING R.
           MOVE P TO R.
           GOBACK.
       END FUNCTION FIRSTVK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FIRSTVK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9 OCCURS 3 VALUE 4.
       01 A PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION FIRSTVK(T (2)) TO A.
           STOP RUN.
       END PROGRAM MAINPK.
