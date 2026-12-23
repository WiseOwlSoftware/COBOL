      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-far
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> D-FATAL-UNCHECKED (docs/conformance section 3): in a record
      *> held as its characters, a store by a subscript out of range
      *> whose place is outside the record is lost, however far the
      *> place is. A read past the end gives spaces, one before the
      *> start the first characters, and a USAGE BIT item zeros.
      *> Each subscript below but the longest stands on occurrence
      *> 1 or 2 when its place is cut to 32 bits (kb/Work PB8320).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63FAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9(18).
       01 J PIC S9(18).
       01 K PIC 9.
       01 R.
          05 T PIC X(4) OCCURS 3.
          05 A PIC X(4).
       01 R9 REDEFINES R PIC X(16).
       01 Q.
          05 B PIC 1(4) USAGE BIT OCCURS 8.
       01 Q9 REDEFINES Q PIC X(4).
       01 S.
          05 O OCCURS 2.
             10 P PIC X(4) OCCURS 2.
       01 S9 REDEFINES S PIC X(16).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AAAABBBBCCCCDDDD" TO R9 S9. MOVE "ZZZZ" TO Q9.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 7
              EVALUATE K
                 WHEN 1 MOVE 1073741825 TO I
                 WHEN 2 MOVE 1073741826 TO I
                 WHEN 3 MOVE 4294967297 TO I
                 WHEN 4 MOVE 999999999999999999 TO I
                 WHEN 5 MOVE -1073741822 TO I
                 WHEN 6 MOVE -4294967294 TO I
                 WHEN 7 MOVE -999999999999999999 TO I
              END-EVALUATE
              DISPLAY "[" T (I) "] [" B (I) "] [" P (I 1) "] ["
                 P (1 I) "]"
              MOVE "****" TO T (I) P (I 1) P (1 I)
              MOVE B"1111" TO B (I)
           END-PERFORM.
           DISPLAY R9 " " S9 " " Q9.
      *> Two subscripts far off on opposite sides do not cancel:
      *> the places are 35 thousand million characters before the
      *> record, 8 thousand million past it, and farther on either
      *> side.
           MOVE 536870913 TO I. MOVE -9999999999 TO J.
           DISPLAY "[" P (I J) "]". MOVE "****" TO P (I J).
           MOVE 2147483649 TO I. MOVE -2147483647 TO J.
           DISPLAY "[" P (I J) "]". MOVE "****" TO P (I J).
           MOVE 999999999999999999 TO I. MOVE -999999999999999999 TO J.
           MOVE "****" TO P (I J).
           MOVE -999999999999999999 TO I. MOVE 999999999999999999 TO J.
           MOVE "****" TO P (I J).
           DISPLAY S9.
           STOP RUN.
