      *>--- conformance-case
      *> id: pb7890_same_as_copies_validation_clauses
      *> rules: [GR-13.18.49.4-1, 2002-GR-13.16.47.3-1,
      *>    2014-GR-13.18.49.3-1, SR-8.4.2.2.1-5]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7890.
      *> §2023:13.18.49.4 GR1: "The effect of the SAME AS clause is as
      *> though the data description identified by data-name-1 had been
      *> coded in place of the SAME AS clause"; its list of excluded
      *> clauses names no validation clause.
      *> DERIVATION:
      *> - A copies B, written after it: INVALID WHEN and the 88 entry
      *>  with VALID (1 to 40) both apply, so 45 is invalid (outside
      *>  the valid set) and 40 is valid.
      *> - D2 copies the group D1 whole. KD in the INVALID clause of V
      *>  names the KD of the same group (§2023:8.4.2.2.1 SR5): "A20"
      *>  is invalid in D1, "B20" is not in D2.
      *> - M2 copies M1, whose clause names N; N "X" is invalid, so
      *>  both messages are "E".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7890C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A SAME AS B.
       01 G.
          05 B PIC 9(2) INVALID WHEN LIM = 9.
             88 B-OK VALUE 1 THRU 40 IS VALID.
       01 LIM PIC 9 VALUE 0.
       01 S PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A.
       01 D1.
          05 KD PIC X.
          05 V PIC 9(2) INVALID WHEN KD = "A".
       01 D2 SAME AS D1.
       01 DS1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR V OF D1.
       01 DS2 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR V OF D2.
       01 NG.
          05 N PIC 9.
       01 M1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR N.
       01 M2 SAME AS M1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 45 TO A
           VALIDATE A
           DISPLAY "[" S "]"
           MOVE 40 TO A
           VALIDATE A
           DISPLAY "[" S "]"
           MOVE 9 TO LIM
           VALIDATE A
           DISPLAY "[" S "]"
           MOVE "A20" TO D1
           MOVE "B20" TO D2
           VALIDATE D1 D2
           DISPLAY "[" DS1 "][" DS2 "]"
           MOVE "X" TO NG
           VALIDATE NG
           DISPLAY "[" M1 "][" M2 "]"
           STOP RUN.
