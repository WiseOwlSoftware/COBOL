      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_5-p2-2
      *> rules: [2002-GR-8.5.1.5.5-p2, 2014-GR-8.5.1.5.5-p2,
      *>    2014-GR-8.5.1.5.3-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.5 p2: a strongly-typed group is coincident with
      *> its first item when that item is of class boolean or pointer,
      *> and the elementary items keep the type's characteristics. A
      *> group that started before its first item would be longer than
      *> the sum of its items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TALIGN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BT TYPEDEF STRONG.
           05  BT-B  PIC 1(8) USAGE BIT.
           05  BT-X  PIC X.
       01  PT TYPEDEF STRONG.
           05  PT-P  USAGE POINTER.
           05  PT-X  PIC X.
       01  B1 TYPE BT.
       01  P1 TYPE PT.
       01  B2 TYPE BT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION BYTE-LENGTH(P1)
               = FUNCTION BYTE-LENGTH(PT-P OF P1) + 1
               DISPLAY "PTR COINCIDENT"
           ELSE
               DISPLAY "PTR SLACK"
           END-IF
           IF FUNCTION BYTE-LENGTH(B1)
               = FUNCTION BYTE-LENGTH(BT-B OF B1) + 1
               DISPLAY "BOOL COINCIDENT"
           ELSE
               DISPLAY "BOOL SLACK"
           END-IF
           MOVE B"10110001" TO BT-B OF B1
           MOVE "Z" TO BT-X OF B1
           MOVE B1 TO B2
           IF BT-B OF B2 = B"10110001" AND BT-X OF B2 = "Z"
               DISPLAY "TYPE KEPT"
           ELSE
               DISPLAY "TYPE LOST"
           END-IF
           STOP RUN.
