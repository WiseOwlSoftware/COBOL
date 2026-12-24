*>--- conformance-case
*> id: pb9245_national_item_part_by_part
*> rules: [GR-8.4.3.3.4-1, GR-8.4.3.3.4-5, GR-14.9.43.4-3, GR-14.9.43.4-6,
*>    GR-14.9.43.4-7, GR-14.9.43.4-8, GR-14.9.48.4-7, GR-14.9.48.4-10,
*>    GR-14.9.48.4-11, GR-14.9.48.4-13, GR-14.9.48.4-14, GR-14.2.3-8,
*>    GR-14.2.3-9]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB9245 - long national items read, stored, strung into and
      *> unstrung a part at a time: L alone, GN one byte into a group, B
      *> longer than any examination needs to look, F a formal parameter.
      *> cite.py --check, each OK:
      *>   8.4.3.3.4 5)  "Reference modification creates a unique data item
      *>     that is a subset of the data item referenced by identifier-1"
      *>   14.9.43.4 7)  "All other portions of the data item referenced by
      *>     identifier-3 will contain data that was present before this
      *>     execution of the STRING statement"
      *>   14.9.48.4 11) "The characters examined, excluding any delimiting
      *>     characters, shall be treated as an elementary national data item"
      *> Derivation:
      *>  1 L all "-". "ABC" into 2 positions is "AB", "Z" into 2 is "Z ",
      *>    ALL "xy" into 3 is "xyx"; the positions between keep "-".
      *>  2 A slice to a slice of the same item that shares no position with
      *>    it: "xyx" into 5 is "xyx  "; "-Z " into 2 is "-Z".
      *>  3 GN filled by twenty slices "abc", its first and last position
      *>    then stored alone; GX and GZ beside it keep "<" and ">".
      *>  4 The whole of GN, after its parts were stored, moved and compared.
      *>  5 STRING three times by one pointer: "ab" stops at the delimiter,
      *>    "!" follows; 9 characters moved, so the pointer is 10.
      *>  6 Pointer 57 of 60: four of the six characters, then GR8's
      *>    overflow at 61. Pointer 0: overflow, nothing moved or changed.
      *>  7 "," ends "one"; the run ";;" is one delimiter and one ";" is
      *>    moved; the third area takes the rest, 51 characters of which
      *>    "three" fits. 60 characters examined: pointer 61, tally 3.
      *>  8 "<>" at 64 and 192 of 200, "<" alone at 100 is none: 63, 126 and
      *>    7 characters. Without a delimiter from 198: "..*" and the end.
      *>  9 BY REFERENCE the formal's stores are in GN (14.2.3 GR8), BY
      *>    CONTENT they are not (GR9); L is by reference both times.
      *> 10 INSPECT of a slice replaces in the slice alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9245N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC N(60).
       01 G.
          05 GX PIC X VALUE "<".
          05 GN PIC N(60).
          05 GZ PIC X VALUE ">".
       01 B PIC N(200).
       01 I PIC 9(3).
       01 P PIC 9(3).
       01 T PIC 9(3).
       01 V1 PIC N(5).
       01 V2 PIC N(5).
       01 V3 PIC N(5).
       01 D1 PIC N(2).
       01 D2 PIC N(2).
       01 D3 PIC N(2).
       01 C1 PIC 9(3).
       01 C2 PIC 9(3).
       01 C3 PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL N"-" TO L
           MOVE N"ABC" TO L(1:2)
           MOVE N"Z" TO L(59:2)
           MOVE ALL N"xy" TO L(4:3)
           DISPLAY "1[" L(1:8) "][" L(57:) "]"
           MOVE L(4:3) TO L(10:5)
           MOVE L(58:3) TO L(20:2)
           DISPLAY "2[" L(9:7) "][" L(19:4) "]"
           MOVE SPACES TO GN
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 20
               MOVE N"abc" TO GN(I * 3 - 2:3)
           END-PERFORM
           MOVE N"#" TO GN(60:1)
           MOVE N"@" TO GN(1:1)
           DISPLAY "3[" GX GN(1:4) GN(57:4) GZ "]"
           MOVE GN TO L
           IF L = GN AND L(60:1) = N"#" DISPLAY "4[SAME]" END-IF
           MOVE ALL N"." TO GN
           MOVE 1 TO P
           PERFORM 3 TIMES
               STRING N"ab,cd" DELIMITED BY N"," N"!" DELIMITED BY SIZE
                   INTO GN WITH POINTER P
               END-STRING
           END-PERFORM
           DISPLAY "5[" GX GN(1:11) "]" P
           MOVE 57 TO P
           STRING N"abcdef" DELIMITED BY SIZE INTO GN WITH POINTER P
               ON OVERFLOW DISPLAY "6[OVERFLOW]"
           END-STRING
           DISPLAY "6[" GN(55:) GZ "]" P
           MOVE 0 TO P
           STRING N"q" DELIMITED BY SIZE INTO GN WITH POINTER P
               ON OVERFLOW DISPLAY "6[OVERFLOW]"
           END-STRING
           DISPLAY "6[" GN(1:1) "]" P
           MOVE SPACES TO GN
           MOVE N"one,two;;three" TO GN(1:14)
           MOVE 1 TO P
           MOVE 0 TO T
           UNSTRING GN DELIMITED BY N"," OR ALL N";"
               INTO V1 DELIMITER IN D1 COUNT IN C1
                    V2 DELIMITER IN D2 COUNT IN C2
                    V3 DELIMITER IN D3 COUNT IN C3
               WITH POINTER P TALLYING IN T
               ON OVERFLOW DISPLAY "7[OVERFLOW]"
               NOT ON OVERFLOW DISPLAY "7[NO OVERFLOW]"
           END-UNSTRING
           DISPLAY "7[" V1 D1 C1 "][" V2 D2 C2 "][" V3 D3 C3 "]" P " " T
           MOVE ALL N"." TO B
           MOVE N"<>" TO B(64:2)
           MOVE N"<>" TO B(192:2)
           MOVE N"<" TO B(100:1)
           MOVE N"*" TO B(200:1)
           MOVE 1 TO P
           UNSTRING B DELIMITED BY N"#" OR N"<>"
               INTO V1 COUNT IN C1 V2 COUNT IN C2 V3 COUNT IN C3
               WITH POINTER P
           END-UNSTRING
           DISPLAY "8[" C1 " " C2 " " C3 "]" P
           MOVE 198 TO P
           UNSTRING B INTO V1 WITH POINTER P
           DISPLAY "8[" V1 "]" P
           CALL "PB9245NS" USING GN L
           DISPLAY "9[" GX GN(1:6) "][" L(54:) "]"
           MOVE N"....." TO GN(1:5)
           CALL "PB9245NS" USING BY CONTENT GN BY REFERENCE L
           DISPLAY "9[" GX GN(1:6) "][" L(54:) "]"
           INSPECT GN(2:3) REPLACING ALL N"." BY N"o"
           DISPLAY "10[" GN(1:6) "]"
           STOP RUN.
       END PROGRAM PB9245N.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9245NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 9(3).
       01 V PIC N(5).
       01 C PIC 9(3).
       LINKAGE SECTION.
       01 F PIC N(60).
       01 H PIC N(60).
       PROCEDURE DIVISION USING F H.
       MAIN-PARA.
           MOVE N"ZY" TO F(1:2)
           MOVE 3 TO Q
           STRING N"mn" DELIMITED BY SIZE INTO F WITH POINTER Q
           MOVE F(1:5) TO H(56:5)
           UNSTRING F DELIMITED BY N"," INTO V COUNT IN C
           DISPLAY "S[" F(1:5) "][" V C "]" Q
           GOBACK.
       END PROGRAM PB9245NS.
