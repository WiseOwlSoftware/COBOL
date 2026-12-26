      *>--- conformance-case
      *> id: search-subscripted-by-enclosing-index-85
      *> rules: [1985-SR-VI.6.22.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: search-subscripted-by-enclosing-index-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.22.3 SR1: "In both formats 1 and 2, identifier-1
      *> must not be subscripted or reference modified". GI is an index
      *> of G, the table that contains H. The text of 2023 forbids only
      *> a subscript at the level that is searched (§2023:14.9.37.3
      *> SR2).
      *> Fails if that later rule is applied at 1985.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRENC85.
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
<<         SEARCH H (GI)
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) = "8"
                   DISPLAY "FOUND " H (GI, HI)
           END-SEARCH.
           STOP RUN.
