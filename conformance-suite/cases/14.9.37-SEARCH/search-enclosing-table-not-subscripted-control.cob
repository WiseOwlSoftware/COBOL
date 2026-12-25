      *>--- conformance-case
      *> id: search-enclosing-table-not-subscripted-control
      *> rules: [SR-14.9.37.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> Control of search-enclosing-table-not-subscripted: the
      *> subscript for G is written on identifier-1 and in the WHEN
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRNEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALS PIC X(6) VALUE "123789".
       01  T REDEFINES T-VALS.
           05  G OCCURS 2 TIMES INDEXED BY GI.
               10  H PIC 9 OCCURS 3 TIMES INDEXED BY HI.
       PROCEDURE DIVISION.
       MAIN-P.
           SET GI TO 2
           SET HI TO 1
           SEARCH H (GI) WHEN H (GI HI) = 8
               DISPLAY "FOUND"
           END-SEARCH
           STOP RUN.
