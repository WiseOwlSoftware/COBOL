      *>--- conformance-case
      *> id: search-subscripted-by-enclosing-index-85-control
      *> rules: [1985-SR-VI.6.22.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of search-subscripted-by-enclosing-index-85: H is
      *> not subscripted. The WHEN phrase subscripts it by GI, so the
      *> row 789 is searched, and 8 is found.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRENC85C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALS PIC X(6) VALUE "123789".
       01  T REDEFINES T-VALS.
           05  G OCCURS 2 TIMES INDEXED BY GI.
               10  H PIC X OCCURS 3 TIMES INDEXED BY HI.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET GI TO 2.
           SET HI TO 1.
           SEARCH H
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) = "8"
                   DISPLAY "FOUND " H (GI, HI)
           END-SEARCH.
           STOP RUN.
