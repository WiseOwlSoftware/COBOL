      *>--- conformance-case
      *> id: pb9240_shared_area_is_a_value
      *> rules: [GR-13.18.44.4-1, GR-14.9.25.4-4, GR-8.4.3.3.4-5, GR-14.2.3-8, GR-14.2.3-9]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The two lines marked 5 show a MOVE between reference-modified
      *> parts of one item that share storage; its result is undefined
      *> (§2002:14.5.9, §2023:14.6.10), so they are WiseOwl's own
      *> determination and the test is not portable.
      *> kb/Work PB9240. The items of a REDEFINES clause share one
      *> storage area (§2023:13.18.44.4 GR1), and that area belongs to
      *> its own record or occurrence only.
      *> 1. A record MOVEd to another record leaves two areas: a store
      *>    into either, through a view or a slice, does not show in
      *>    the other (§2023:14.9.25.4 GR4).
      *> 2. The same between two occurrences of a table.
      *> 3. INITIALIZE of one occurrence leaves the other as it is.
      *> 4. BY CONTENT the callee's stores stay in the callee's record
      *>    (§2023:14.2.3 GR9), BY REFERENCE they reach the argument
      *>    (GR8).
      *> 5. A slice stored into its own item takes the characters the
      *>    sender had before the store (§2023:8.4.3.3.4 GR5).
      *> 6. The rules of 1 and 2 for long items stored into by slices.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9240.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
          05 K1 PIC X(2) VALUE "K1".
          05 D1 PIC X(8) VALUE "20261224".
          05 E1 REDEFINES D1.
             10 Y1 PIC 9(4).
             10 M1 PIC 99.
             10 A1 PIC 99.
          05 S1 PIC X(6) VALUE "abcdef".
       01 R2.
          05 K2 PIC X(2) VALUE "K2".
          05 D2 PIC X(8) VALUE SPACES.
          05 E2 REDEFINES D2.
             10 Y2 PIC 9(4).
             10 M2 PIC 99.
             10 A2 PIC 99.
          05 S2 PIC X(6) VALUE SPACES.
       01 R3 PIC X(16).
       01 T.
          05 O OCCURS 3 TIMES.
             10 N PIC 9(4).
             10 X REDEFINES N.
                15 X1 PIC XX.
                15 X2 PIC XX.
             10 S PIC X(4).
       01 B PIC X(100) VALUE "0123456789".
       01 U1.
          05 UK PIC X.
          05 UL PIC X(120).
       01 U2.
          05 VK PIC X.
          05 VL PIC X(120).
       01 V.
          05 VO OCCURS 2 TIMES.
             10 VX PIC X(110).
             10 VN PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE R1 TO R2
           MOVE 1999 TO Y1
           MOVE "XY" TO S1 (2:2)
           DISPLAY "1[" R1 "][" R2 "]"
           MOVE 7 TO A2
           MOVE "Z" TO S2 (6:1)
           DISPLAY "1[" R1 "][" R2 "]"
           MOVE R2 TO R1
           MOVE 12 TO A1
           DISPLAY "1[" D1 "][" D2 "][" S1 "][" S2 "]"
           MOVE SPACES TO T
           MOVE 1234 TO N (1)
           MOVE "slic" TO S (1)
           MOVE O (1) TO O (2)
           MOVE "99" TO X2 (1)
           MOVE "I" TO S (1) (3:1)
           DISPLAY "2[" O (1) "][" O (2) "][" O (3) "]"
           MOVE O (2) TO O (3)
           MOVE "77" TO X1 (2)
           DISPLAY "2[" O (1) "][" O (2) "][" O (3) "]"
           INITIALIZE O (2)
           DISPLAY "3[" O (1) "][" O (2) "][" O (3) "]"
           CALL "PB9240S" USING BY CONTENT R1
           DISPLAY "4[" R1 "]"
           MOVE R1 TO R3
           CALL "PB9240S" USING BY REFERENCE R3
           DISPLAY "4[" R3 "][" R1 "]"
           MOVE B (1:9) TO B (2:9)
           DISPLAY "5[" B (1:12) "]"
           MOVE B (3:4) TO B (1:4)
           DISPLAY "5[" B (1:12) "]"
           MOVE SPACES TO U1
           MOVE "ab" TO UL (1:2)
           MOVE "yz" TO UL (119:)
           MOVE U1 TO U2
           MOVE "+" TO UL (2:1)
           MOVE "=" TO VL (120:1)
           DISPLAY "6[" UL (1:4) "][" UL (117:4) "]"
           DISPLAY "6[" VL (1:4) "][" VL (117:4) "]"
           MOVE SPACES TO V
           MOVE "first" TO VX (1) (106:5)
           MOVE VO (1) TO VO (2)
           MOVE "F" TO VX (1) (106:1)
           MOVE 5 TO VN (2)
           DISPLAY "6[" VO (1) (105:7) "][" VO (2) (105:7) "]"
           STOP RUN.
       END PROGRAM PB9240.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9240S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W.
          05 WD PIC X(8).
          05 WE REDEFINES WD.
             10 WY PIC 9(4).
             10 FILLER PIC X(4).
       LINKAGE SECTION.
       01 L.
          05 LK PIC X(2).
          05 LD PIC X(8).
          05 LE REDEFINES LD.
             10 LY PIC 9(4).
             10 LM PIC 99.
             10 LA PIC 99.
          05 LS PIC X(6).
       PROCEDURE DIVISION USING L.
       MAIN-PARA.
           MOVE LD TO WD
           ADD 1 TO LY
           MOVE "!" TO LS (1:1)
           DISPLAY "S[" L "][" WY "]"
           EXIT PROGRAM.
       END PROGRAM PB9240S.
