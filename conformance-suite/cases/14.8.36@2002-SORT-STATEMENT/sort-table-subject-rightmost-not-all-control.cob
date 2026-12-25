      *>--- conformance-case
      *> id: sort-table-subject-rightmost-not-all-control
      *> rules: [2002-SR-14.8.36.2-13]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> Control of sort-table-subject-rightmost-not-all: the rightmost
      *> subscript is the word ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 ROW OCCURS 2.
              10 E PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ZERO TO T
           SORT E (1, ALL) ASCENDING
           DISPLAY "DONE"
           STOP RUN.
