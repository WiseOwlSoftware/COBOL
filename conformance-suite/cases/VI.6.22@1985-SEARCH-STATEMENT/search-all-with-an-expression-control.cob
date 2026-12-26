      *>--- conformance-case
      *> id: search-all-with-an-expression-control
      *> rules: [1985-SR-VI.6.22.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of search-all-with-a-key-in-the-expression and
      *> search-all-with-the-index-in-the-expression: the same program
      *> without the violation.
      *> V (1) is 2, so the element whose K is 3 is found, and its V is
      *> 7.
      *> The second SEARCH statement: IY is the second index-name of the
      *> table and is 1. A sending operand must not "be subscripted by
      *> the first index-name associated with identifier-1"
      *> (§1985:VI.6.22.3 SR4), so V (IY) is legal, and the same element
      *> is found. Fails if every index-name of the table is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRAEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 TIMES
               ASCENDING KEY IS K K2 INDEXED BY IX IY.
               10  K  PIC 9(2).
               10  K2 PIC 9(2).
               10  V  PIC 9(2).
       01  V-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "010102020105030107" TO T.
           SEARCH ALL E WHEN K (IX) = V (1) + 1
               MOVE V (IX) TO V-E
               DISPLAY "FOUND " V-E
           END-SEARCH.
           SET IY TO 1.
           SEARCH ALL E WHEN K (IX) = V (IY) + 1
               MOVE V (IX) TO V-E
               DISPLAY "FOUND " V-E
           END-SEARCH.
           STOP RUN.
