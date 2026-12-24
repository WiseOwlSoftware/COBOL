*>--- conformance-case
*> id: pb9245_boolean_and_table_part_by_part
*> rules: [GR-8.4.3.3.4-1, GR-8.4.3.3.4-5, GR-14.9.43.4-6, GR-14.9.43.4-7,
*>    GR-14.9.43.4-8, GR-14.9.48.4-11]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB9245 - long boolean items and the long elements of a table
      *> read, stored, strung into and unstrung a part at a time.
      *> cite.py --check, each OK:
      *>   8.4.3.3.4 5)  "Reference modification creates a unique data item
      *>     that is a subset of the data item referenced by identifier-1"
      *>   14.6.8.6 "with zero fill or truncation to the right, as required"
      *>   14.9.43.4 7)  "All other portions of the data item referenced by
      *>     identifier-3 will contain data that was present before this
      *>     execution of the STRING statement"
      *> Derivation:
      *>  1 B is 1010... "11" into 4 positions is "1100"; those four into
      *>    three are "110", after position 117, which is odd and so "1".
      *>  2 NB is zeros, two bytes a position: "1" into 2 is "10", "111"
      *>    into the last one is "1"; NX and NZ keep "<" and ">".
      *>  3 "XYZ" into 2 positions is "XY", one position later in each
      *>    element, the rest of the element unchanged.
      *>  4 Pointer 98 of 100: three of five characters, GR8's overflow at
      *>    101; the element that follows keeps its first characters.
      *>  5 The same bytes by the group: position 196 is E(2)(96:1). Moved
      *>    into the last seven positions of E(1), "a" stands before them.
      *>  6 "bXY...": "Y" ends the field "bX", two characters.
      *>  7 The last position of each boolean element is stored alone, so
      *>    the two are equal, and the second does not begin with it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9245B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(120).
       01 N.
          05 NX PIC X VALUE "<".
          05 NB PIC 1(60) USAGE NATIONAL.
          05 NZ PIC X VALUE ">".
       01 G.
          05 E PIC X(100) OCCURS 3.
       01 H.
          05 BE PIC 1(100) OCCURS 2.
       01 I PIC 9.
       01 P PIC 9(3).
       01 V PIC X(5).
       01 C PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL B"10" TO B
           MOVE B"11" TO B(1:4)
           MOVE B(1:4) TO B(118:3)
           DISPLAY "1[" B(1:8) "][" B(117:) "]"
           MOVE ALL B"0" TO NB
           MOVE B"1" TO NB(2:2)
           MOVE B"111" TO NB(60:1)
           DISPLAY "2[" NX NB(1:4) "][" NB(58:3) NZ "]"
           MOVE ALL "a" TO E(1)
           MOVE ALL "b" TO E(2)
           MOVE ALL "c" TO E(3)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               MOVE "XYZ" TO E(I)(I:2)
           END-PERFORM
           DISPLAY "3[" E(1)(1:5) "][" E(2)(1:5) "][" E(3)(1:5) "]"
           MOVE 98 TO P
           MOVE 2 TO I
           STRING "12345" DELIMITED BY SIZE INTO E(I) WITH POINTER P
               ON OVERFLOW DISPLAY "4[OVERFLOW]"
           END-STRING
           DISPLAY "4[" E(2)(96:) "][" E(3)(1:5) "]" P
           DISPLAY "5[" G(196:7) "]"
           MOVE G(196:7) TO E(1)(94:)
           DISPLAY "5[" E(1)(92:) "]"
           UNSTRING E(I) DELIMITED BY "Y" INTO V COUNT IN C
           DISPLAY "6[" V "]" C
           MOVE ALL B"0" TO BE(1) BE(2)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
               MOVE B"1" TO BE(I)(100:1)
           END-PERFORM
           DISPLAY "7[" BE(1)(99:2) "][" BE(2)(1:2) "][" BE(2)(99:2) "]"
           IF BE(1) = BE(2) DISPLAY "7[EQUAL]" END-IF
           STOP RUN.
