      *>--- conformance-case
      *> id: pb8190_strong_type_occurrences_are_items
      *> rules: [GR-8.5.3.1-p6, 2002-GR-8.5.3-p6, 2014-GR-8.5.3-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8190. "Two type declarations are considered
      *> equivalent when they have the same type-name, and for each
      *> elementary item in one type declaration there is a
      *> corresponding elementary item in the other type declaration,
      *> starting at the same relative byte position and having the same
      *> length in bytes" (2002 and 2014 8.5.3, 2023 8.5.3.1). Each
      *> occurrence of a table is an item, and OCCURS is not one of the
      *> clauses the rule then compares, so a table and the entries that
      *> spell its occurrences out are equivalent. A compiler that
      *> measures the entry instead of the occurrences refuses this
      *> program. The two REC-T: characters 1-6 three PIC X(2), 7-10
      *> twice PIC X with PIC 9, 11-14 a group table of one item.
      *> 1  the argument as the called program reads it.
      *> 2  a MOVE from the one declaration to the other.
      *> 3  a MOVE back, and the caller's own items after the return.
      *> 4  a part to the part at its position: characters 7-8 of each.
      *> The refused twins are pb8190-strong-type-occurs-argument and
      *> pb8190-strong-type-occurs-move.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  F PIC X(2) OCCURS 3.
           05  G OCCURS 2.
               10  A PIC X.
               10  N PIC 9.
           05  H OCCURS 2.
               10  K PIC X(2).
       01  R TYPE REC-T IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO F OF R (1).
           MOVE "CD" TO F OF R (2).
           MOVE "EF" TO F OF R (3).
           MOVE "G" TO A OF R (1).
           MOVE 1 TO N OF R (1).
           MOVE "H" TO A OF R (2).
           MOVE 2 TO N OF R (2).
           MOVE "IJ" TO K OF R (1).
           MOVE "KL" TO K OF R (2).
           CALL "PB8190S" AS NESTED USING R.
           DISPLAY "3 " F OF R (1) F OF R (2) F OF R (3)
               A OF R (1) N OF R (1) A OF R (2) N OF R (2)
               K OF R (1) K OF R (2).
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8190S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  F1 PIC X(2).
           05  F2 PIC X(2).
           05  F3 PIC X(2).
           05  G1.
               10  A1 PIC X.
               10  N1 PIC 9.
           05  A2 PIC X.
           05  N2 PIC 9.
           05  K PIC X(2) OCCURS 2.
       01  S TYPE REC-T.
       LINKAGE SECTION.
       01  P TYPE REC-T.
       PROCEDURE DIVISION USING P.
       SUB-PARA.
           DISPLAY "1 " F1 OF P F2 OF P F3 OF P A1 OF P N1 OF P
               A2 OF P N2 OF P K OF P (1) K OF P (2).
           MOVE R TO S.
           DISPLAY "2 " F1 OF S F2 OF S F3 OF S A1 OF S N1 OF S
               A2 OF S N2 OF S K OF S (1) K OF S (2).
           MOVE "XY" TO F3 OF S.
           MOVE 9 TO N2 OF S.
           MOVE "ZW" TO K OF S (2).
           MOVE S TO P.
           MOVE "Q" TO A OF R (1).
           MOVE G OF R (1) TO G1 OF S.
           DISPLAY "4 " A1 OF S N1 OF S.
           GOBACK.
       END PROGRAM PB8190S.
       END PROGRAM PB8190M.
