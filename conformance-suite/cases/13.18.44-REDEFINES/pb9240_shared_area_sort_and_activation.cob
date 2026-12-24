      *>--- conformance-case
      *> id: pb9240_shared_area_sort_and_activation
      *> rules: [GR-13.18.44.4-1, GR-14.9.40.4-24, GR-8.4.3.3.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9240. The items of a REDEFINES clause share one
      *> storage area (§2023:13.18.44.4 GR1), and that area belongs to
      *> its own occurrence or activation only.
      *> 1. SORT of a table places each element, with what its views
      *>    and slices stored, where its key belongs
      *>    (§2023:14.9.40.4 GR24), and a store into one element
      *>    afterwards changes that element alone.
      *> 2. LOCAL-STORAGE is one area for each activation: the inner
      *>    activation's stores do not show in the outer one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9240T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 T.
          05 O OCCURS 4 TIMES ASCENDING KEY IS N.
             10 N PIC 99.
             10 X REDEFINES N.
                15 X1 PIC X.
                15 X2 PIC X.
             10 S PIC X(4).
       01 LVL PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
              MOVE "...." TO S (I)
              COMPUTE N (I) = 50 - I * 10
              MOVE I TO S (I) (I:1)
              MOVE I TO X2 (I)
           END-PERFORM
           DISPLAY "1[" T "]"
           SORT O
           DISPLAY "1[" T "]"
           MOVE "9" TO X1 (2)
           MOVE "**" TO S (3) (1:2)
           DISPLAY "1[" T "]"
           CALL "PB9240L" USING LVL
           STOP RUN.
       END PROGRAM PB9240T.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9240L IS RECURSIVE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 G PIC X(4) VALUE "init".
       01 H REDEFINES G.
          05 H1 PIC X.
          05 H2 PIC X(3).
       01 B PIC X(6) VALUE "------".
       01 NXT PIC 9.
       LINKAGE SECTION.
       01 L PIC 9.
       PROCEDURE DIVISION USING L.
       MAIN-PARA.
           DISPLAY "2" L "[" G "][" B "]"
           MOVE L TO H1
           MOVE L TO B (L:1)
           IF L > 1
              SUBTRACT 1 FROM L GIVING NXT
              CALL "PB9240L" USING NXT
           END-IF
           DISPLAY "2" L "[" G "][" B "]"
           GOBACK.
       END PROGRAM PB9240L.
