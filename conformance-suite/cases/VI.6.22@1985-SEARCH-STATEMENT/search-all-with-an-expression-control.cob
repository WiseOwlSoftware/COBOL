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
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRAEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 TIMES
               ASCENDING KEY IS K K2 INDEXED BY IX.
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
           STOP RUN.
