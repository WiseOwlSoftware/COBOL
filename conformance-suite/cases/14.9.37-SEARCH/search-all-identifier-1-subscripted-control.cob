      *>--- conformance-case
      *> id: search-all-identifier-1-subscripted-control
      *> rules: [SR-14.9.37.3-2, 2002-SR-14.8.34.2-1,
      *>    2014-SR-14.9.34.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of search-all-identifier-1-subscripted: the same
      *> program with identifier-1 not subscripted. K is in order and
      *> its third occurrence is 03, so the WHEN phrase is executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHALLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 4 TIMES ASCENDING KEY IS K INDEXED BY IX.
               10  K PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "01020304" TO T.
           SET IX TO 1.
           SEARCH ALL E
               AT END DISPLAY "NOT FOUND"
               WHEN K (IX) = 03 DISPLAY "FOUND"
           END-SEARCH.
           STOP RUN.
