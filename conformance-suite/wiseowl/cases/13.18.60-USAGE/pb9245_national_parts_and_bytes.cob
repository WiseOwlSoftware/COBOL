*>--- conformance-case
*> id: pb9245_national_parts_and_bytes
*> rules: [GR-13.18.60.4-8, GR-13.18.44.4-1, GR-8.4.3.3.4-5]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB9245 - THE BYTES OF A NATIONAL ITEM STORED AND READ BY
      *> PARTS, through an alphanumeric item that redefines it. The size and
      *> the representation are the implementor's:
      *>   cite.py --check 13.18.60.4 "Each implementor shall specify the size
      *>   and representation of characters stored for usage NATIONAL"
      *>   -> OK  13.18.60.4 8)
      *> and WiseOwl COBOL's are UTF-16, two bytes, the high-order one first
      *> (D-N1, D-N3), so position n of GN is bytes 2n-1 and 2n of GA
      *> (13.18.44.4 GR1: one storage area). GN stands one byte into G.
      *> Derivation:
      *>  1 U+20AC at position 2 is bytes 3-4, 20 AC.
      *>  2 Bytes 5-6 = 00 41 is position 3, "A".
      *>  3 U+FFFE and U+00FF at 59-60 are bytes 117-120, FF FE 00 FF, and
      *>    read back as they were stored.
      *>  4 Four bytes stored from an even one, 00 42 00 43 at 10-13, over
      *>    spaces (00 20): position 5 is 00 00, 6 is 42 00, 7 is 43 20.
      *>  5 STRING stores U+263A and "k" at 10-11: bytes 19-22; pointer 12.
      *>  6 UNSTRING by U+263A examines the 9 positions before it.
      *>  7 Seventeen characters at once, one of them then U+FF41: position 27
      *>    is bytes 53-54 and the sixteen beside it are as they were.
      *>  8 The group's bytes: GX, then GN's from the second on, GZ last.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9245B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GX PIC X VALUE "<".
          05 GN PIC N(60).
          05 GA REDEFINES GN PIC X(120).
          05 GZ PIC X VALUE ">".
       01 P PIC 9(3).
       01 V PIC N(5).
       01 C PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO GN
           MOVE NX"20AC" TO GN(2:1)
           IF GA(3:2) = X"20AC" DISPLAY "1 OK" END-IF
           MOVE X"0041" TO GA(5:2)
           DISPLAY "2 " GN(3:1)
           MOVE NX"FFFE00FF" TO GN(59:2)
           IF GA(117:4) = X"FFFE00FF" DISPLAY "3 OK" END-IF
           IF GN(59:1) = NX"FFFE" AND GN(60:1) = NX"00FF"
               DISPLAY "3 OK"
           END-IF
           MOVE X"00420043" TO GA(10:4)
           IF GN(5:3) = NX"000042004320" DISPLAY "4 OK" END-IF
           MOVE 10 TO P
           STRING NX"263A" N"k" DELIMITED BY SIZE INTO GN WITH POINTER P
           IF GA(19:4) = X"263A006B" DISPLAY "5 OK " P END-IF
           UNSTRING GN DELIMITED BY NX"263A" INTO V COUNT IN C
           DISPLAY "6 " C
           MOVE N"abcdefghijklmnopq" TO GN(20:17)
           MOVE NX"FF41" TO GN(27:1)
           IF GA(53:2) = X"FF41" DISPLAY "7 " GN(20:7) GN(28:9) END-IF
           IF G(1:1) = "<" AND G(4:2) = X"20AC" AND G(122:1) = ">"
               DISPLAY "8 OK"
           END-IF
           STOP RUN.
       END PROGRAM PB9245B.
