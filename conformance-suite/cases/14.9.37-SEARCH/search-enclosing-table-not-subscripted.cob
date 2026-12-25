      *>--- conformance-case
      *> id: search-enclosing-table-not-subscripted
      *> rules: [SR-14.9.37.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: search-enclosing-table-not-subscripted-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR3. The searched table H is contained in the
      *> table G, for which "the subscripting is still required". The
      *> marked SEARCH statement writes no subscript for G anywhere: not
      *> on identifier-1, and not in the WHEN phrase, where
      *> §2023:14.9.37.4 GR1 has the user specify it. The reference in
      *> the WHEN phrase breaks §2023:8.4.2.3.3 SR3 too. No program
      *> breaks this rule alone: where only identifier-1 lacks the
      *> subscript, §2023:8.4.2.3.3 SR5 a) lets the subject of a SEARCH
      *> statement be written without one.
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
<<         SEARCH H WHEN H (HI) = 8
               DISPLAY "FOUND"
           END-SEARCH
           STOP RUN.
