      *>--- conformance-case
      *> id: search-all-with-a-key-in-the-expression
      *> rules: [1985-SR-VI.6.22.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: search-all-with-an-expression-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.22.3 SR4: "Identifier-3, identifier-4, or
      *> identifiers specified in arithmetic-expression-1,
      *> arithmetic-expression-2 must not be referenced in the KEY IS
      *> phrase in the OCCURS clause referenced by identifier-1 or be
      *> subscripted by the first index-name associated with
      *> identifier-1."
      *> K2 is a key of E. Its subscript is no index-name, so only the
      *> first prohibition is broken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRAEXK.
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
<<         SEARCH ALL E WHEN K (IX) = K2 (1) + 1
               MOVE V (IX) TO V-E
               DISPLAY "FOUND " V-E
           END-SEARCH.
           SET IY TO 1.
           SEARCH ALL E WHEN K (IX) = V (IY) + 1
               MOVE V (IX) TO V-E
               DISPLAY "FOUND " V-E
           END-SEARCH.
           STOP RUN.
