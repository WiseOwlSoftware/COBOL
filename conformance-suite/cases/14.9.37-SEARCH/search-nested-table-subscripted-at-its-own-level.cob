      *>--- conformance-case
      *> id: search-nested-table-subscripted-at-its-own-level
      *> rules: [SR-14.9.37.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: search-enclosing-table-not-subscripted-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR2: "identifier-1 shall not be subscripted at
      *> the level for which the SEARCH is applicable." H is a table in
      *> the table G. SR3 requires the subscript of G; the marked
      *> statement writes one for H too.
      *> Fails if a subscript is refused only where no other table
      *> contains identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRNOWN.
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
<<         SEARCH H (GI HI) WHEN H (GI HI) = 8
               DISPLAY "FOUND"
           END-SEARCH
           STOP RUN.
