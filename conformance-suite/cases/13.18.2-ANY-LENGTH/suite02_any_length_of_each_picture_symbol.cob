      *>--- conformance-case
      *> id: suite02_any_length_of_each_picture_symbol
      *> rules: [SR-13.18.2.3-1, 2014-SR-13.18.2.2-1,
      *>    2002-SR-13.16.2.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.2.2 SR4 (§2014:13.18.2.2 SR1 and §2023:13.18.2.3
      *> SR1 the same): the character-string of the PICTURE clause of
      *> an ANY LENGTH item is "one instance of the picture symbols
      *> 'N', 'X', or '1'". The function has a parameter of each
      *> symbol, and each has the length and the value of its argument.
      *> Fails if a symbol is refused or an item has one position.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. R7AAL2.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LX PIC X ANY LENGTH.
       01  LN PIC N ANY LENGTH.
       01  LB PIC 1 ANY LENGTH.
       01  R PIC X(3).
       PROCEDURE DIVISION USING LX LN LB RETURNING R.
       MAIN-P.
           MOVE "???" TO R
           IF FUNCTION LENGTH (LX) = 2 AND LX = "AB"
               MOVE "X" TO R (1:1) END-IF
           IF FUNCTION LENGTH (LN) = 3 AND LN = N"CDE"
               MOVE "N" TO R (2:1) END-IF
           IF FUNCTION LENGTH (LB) = 4 AND LB = B"1010"
               MOVE "1" TO R (3:1) END-IF
           GOBACK.
       END FUNCTION R7AAL2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7AAL1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION R7AAL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WX PIC X(2) VALUE "AB".
       01  WN PIC N(3) VALUE N"CDE".
       01  WB PIC 1(4) VALUE B"1010".
       01  W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION R7AAL2 (WX WN WB) TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM R7AAL1.
