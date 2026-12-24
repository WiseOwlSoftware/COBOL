*>--- conformance-case
*> id: pb9245_overlap_in_long_items
*> rules: [GR-14.6.10-1, GR-14.9.43.4-10, GR-14.9.48.4-18]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB9245 - a sender and a receiver that share positions of ONE
      *> LONG item, whose characters WiseOwl COBOL stores in place: the
      *> documented choices are those of a short item. Four holders of the
      *> characters: N a national item, G one a byte into a group, X an
      *> alphanumeric item, F a formal parameter over N's item.
      *> cite.py --check, each OK:
      *>   14.6.10 1)    "the result of the statement is undefined"
      *>   14.9.43.4 10) and 14.9.48.4 18) "the result of the execution of
      *>     this statement is undefined, even if they are defined by the
      *>     same data description entry"
      *> Derivation, from the determinations:
      *>  1 2 MOVE stores the sender as it stood before the store (D-OVL1),
      *>    to the right and to the left of itself.
      *>  3 Each sender after the first is read when its transfer begins
      *>    (D-STR1): "XY", then the "XY" just stored, then that one again.
      *>    Read before the statement they would give XYABCDGHIJ.
      *>  4 One sender over its own transfer is as it stood when the transfer
      *>    began: six characters from position 3, pointer 9.
      *>  5 The delimiter is what the first transfer left, "x" (D-STR2): "12".
      *>    Read before the statement it would be "," and give x12x34ghij.
      *>  6 The sender is read again before the second receiving area
      *>    (D-UNS1): "ab" was stored over "cd". A copy would give "cd".
      *>  7 The run of the ALL delimiter is measured after the store of the
      *>    receiving area (D-UNS2): the "a" stored over the second ";"
      *>    ends it, so the next area is "a". A copy would give "cd".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9245O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LN PIC N(60).
       01 G.
          05 GX PIC X VALUE "<".
          05 GN PIC N(60).
          05 GZ PIC X VALUE ">".
       01 LX PIC X(120).
       01 P PIC 9(3).
       01 VN PIC N(5).
       01 VX PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"ABCDEFGHIJ" TO LN
           MOVE LN(1:9) TO LN(2:9)
           DISPLAY "N1[" LN(1:12) "]"
           MOVE LN(3:6) TO LN(1:6)
           DISPLAY "N2[" LN(1:12) "]"
           MOVE N"ABCDEFGHIJ" TO LN
           STRING N"XY" LN(1:2) LN(3:2) DELIMITED BY SIZE
               INTO LN
           DISPLAY "N3[" LN(1:12) "]"
           MOVE N"ABCDEFGHIJ" TO LN
           MOVE 3 TO P
           STRING LN(1:6) DELIMITED BY SIZE INTO LN WITH POINTER P
           DISPLAY "N4[" LN(1:12) "]" P
           MOVE N",bcdefghij" TO LN
           STRING N"x" DELIMITED BY SIZE N"12x34" DELIMITED BY LN(1:1)
               INTO LN
           DISPLAY "N5[" LN(1:12) "]"
           MOVE N"ab,cd,ef" TO LN
           UNSTRING LN DELIMITED BY N"," INTO LN(4:2) VN
           DISPLAY "N6[" LN(1:12) "][" VN "]"
           MOVE N"ab;;;cd" TO LN
           UNSTRING LN DELIMITED BY ALL N";" INTO LN(4:1) VN
           DISPLAY "N7[" LN(1:12) "][" VN "]"
           MOVE N"ABCDEFGHIJ" TO GN
           MOVE GN(1:9) TO GN(2:9)
           DISPLAY "G1[" GN(1:12) "]"
           MOVE GN(3:6) TO GN(1:6)
           DISPLAY "G2[" GN(1:12) "]"
           MOVE N"ABCDEFGHIJ" TO GN
           STRING N"XY" GN(1:2) GN(3:2) DELIMITED BY SIZE
               INTO GN
           DISPLAY "G3[" GN(1:12) "]"
           MOVE N"ABCDEFGHIJ" TO GN
           MOVE 3 TO P
           STRING GN(1:6) DELIMITED BY SIZE INTO GN WITH POINTER P
           DISPLAY "G4[" GN(1:12) "]" P
           MOVE N",bcdefghij" TO GN
           STRING N"x" DELIMITED BY SIZE N"12x34" DELIMITED BY GN(1:1)
               INTO GN
           DISPLAY "G5[" GN(1:12) "]"
           MOVE N"ab,cd,ef" TO GN
           UNSTRING GN DELIMITED BY N"," INTO GN(4:2) VN
           DISPLAY "G6[" GN(1:12) "][" VN "]"
           MOVE N"ab;;;cd" TO GN
           UNSTRING GN DELIMITED BY ALL N";" INTO GN(4:1) VN
           DISPLAY "G7[" GN(1:12) "][" VN "]"
           DISPLAY "G[" GX GZ "]"
           MOVE "ABCDEFGHIJ" TO LX
           MOVE LX(1:9) TO LX(2:9)
           DISPLAY "X1[" LX(1:12) "]"
           MOVE LX(3:6) TO LX(1:6)
           DISPLAY "X2[" LX(1:12) "]"
           MOVE "ABCDEFGHIJ" TO LX
           STRING "XY" LX(1:2) LX(3:2) DELIMITED BY SIZE
               INTO LX
           DISPLAY "X3[" LX(1:12) "]"
           MOVE "ABCDEFGHIJ" TO LX
           MOVE 3 TO P
           STRING LX(1:6) DELIMITED BY SIZE INTO LX WITH POINTER P
           DISPLAY "X4[" LX(1:12) "]" P
           MOVE ",bcdefghij" TO LX
           STRING "x" DELIMITED BY SIZE "12x34" DELIMITED BY LX(1:1)
               INTO LX
           DISPLAY "X5[" LX(1:12) "]"
           MOVE "ab,cd,ef" TO LX
           UNSTRING LX DELIMITED BY "," INTO LX(4:2) VX
           DISPLAY "X6[" LX(1:12) "][" VX "]"
           MOVE "ab;;;cd" TO LX
           UNSTRING LX DELIMITED BY ALL ";" INTO LX(4:1) VX
           DISPLAY "X7[" LX(1:12) "][" VX "]"
           CALL "PB9245OS" USING LN
           STOP RUN.
       END PROGRAM PB9245O.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9245OS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC 9(3).
       01 VN PIC N(5).
       LINKAGE SECTION.
       01 F PIC N(60).
       PROCEDURE DIVISION USING F.
       MAIN-PARA.
           MOVE N"ABCDEFGHIJ" TO F
           MOVE F(1:9) TO F(2:9)
           DISPLAY "F1[" F(1:12) "]"
           MOVE F(3:6) TO F(1:6)
           DISPLAY "F2[" F(1:12) "]"
           MOVE N"ABCDEFGHIJ" TO F
           STRING N"XY" F(1:2) F(3:2) DELIMITED BY SIZE
               INTO F
           DISPLAY "F3[" F(1:12) "]"
           MOVE N"ABCDEFGHIJ" TO F
           MOVE 3 TO P
           STRING F(1:6) DELIMITED BY SIZE INTO F WITH POINTER P
           DISPLAY "F4[" F(1:12) "]" P
           MOVE N",bcdefghij" TO F
           STRING N"x" DELIMITED BY SIZE N"12x34" DELIMITED BY F(1:1)
               INTO F
           DISPLAY "F5[" F(1:12) "]"
           MOVE N"ab,cd,ef" TO F
           UNSTRING F DELIMITED BY N"," INTO F(4:2) VN
           DISPLAY "F6[" F(1:12) "][" VN "]"
           MOVE N"ab;;;cd" TO F
           UNSTRING F DELIMITED BY ALL N";" INTO F(4:1) VN
           DISPLAY "F7[" F(1:12) "][" VN "]"
           GOBACK.
       END PROGRAM PB9245OS.
