      *>--- conformance-case
      *> id: search-of-an-item-without-occurs-85-control
      *> rules: [1985-SR-VI.6.22.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of search-of-an-item-without-occurs-85:
      *> identifier-1 is a table with an index. The search starts at the
      *> first element and finds the third.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABC".
           05  E PIC X OCCURS 3 TIMES INDEXED BY IX.
       01  PLAIN PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1.
           SEARCH E
               AT END DISPLAY "NOT FOUND"
               WHEN E (IX) = "C" DISPLAY "FOUND " E (IX).
           STOP RUN.
