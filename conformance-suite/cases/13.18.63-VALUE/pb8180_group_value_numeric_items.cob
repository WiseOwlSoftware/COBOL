      *>--- conformance-case
      *> id: pb8180_group_value_numeric_items
      *> rules: [GR-13.18.63.4-5, 1985-GR-VI.5.15.6-3,
      *>    2002-GR-13.16.61.3-5, 2014-GR-13.18.63.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB8180. The VALUE of a group over numeric items.
      *> §2023:13.18.63.4 GR5: "the group area is initialized without
      *> consideration for the individual elementary or group items
      *> contained within this group", so each numeric item starts
      *> with the characters of the literal at its positions. No
      *> statement refers to a group: that must not matter.
      *> DERIVATION, by the class condition (a numeric item is NUMERIC
      *> when its content is digits, with a valid separate sign):
      *>   N1 is A4, N2 is two spaces, SL is X1 and SB is 2+ (S9
      *>   TRAILING SEPARATE, valid), SM is +7 (valid);
      *>   T5 is 12, AB, 56; T6 is 1 Z 1 Z; N7 is Q9 below a
      *>   REDEFINES pair; N9 is ZZ in both occurrences of a table
      *>   whose entry carries the VALUE; NZ is 000 under VALUE ZERO.
      *> C is a program placed in its initial state at each CALL: the
      *> second CALL finds the characters again after the first moved
      *> 77 to the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8180N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1 VALUE "A4".
          05 N1 PIC 9(2).
       01 G2 VALUE SPACES.
          05 N2 PIC 9(2).
       01 G3 VALUE "X12++7".
          05 SL PIC S9 SIGN LEADING SEPARATE.
          05 SB PIC S9 SIGN TRAILING SEPARATE.
          05 SM PIC S9 SIGN LEADING SEPARATE.
       01 G5 VALUE "12AB56".
          05 T5 OCCURS 3 TIMES.
             10 N5 PIC 99.
       01 G6 VALUE "1Z1Z".
          05 T6 OCCURS 4 TIMES PIC 9.
       01 G7 VALUE "Q9".
          05 S7.
             10 N7 PIC 99.
          05 R7 REDEFINES S7.
             10 X7 PIC XX.
       01 G9.
          05 S9 OCCURS 2 TIMES VALUE "ZZ".
             10 N9 PIC 99.
       01 GZ VALUE ZERO.
          05 NZ PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N1 IS NUMERIC DISPLAY "N1 NUMERIC"
             ELSE DISPLAY "N1 NOT NUMERIC".
           IF N2 IS NUMERIC DISPLAY "N2 NUMERIC"
             ELSE DISPLAY "N2 NOT NUMERIC".
           IF SL IS NUMERIC DISPLAY "SL NUMERIC"
             ELSE DISPLAY "SL NOT NUMERIC".
           IF SB IS NUMERIC DISPLAY "SB NUMERIC"
             ELSE DISPLAY "SB NOT NUMERIC".
           IF SM IS NUMERIC DISPLAY "SM NUMERIC"
             ELSE DISPLAY "SM NOT NUMERIC".
           IF N5 (1) IS NUMERIC DISPLAY "N5 1 NUMERIC"
             ELSE DISPLAY "N5 1 NOT NUMERIC".
           IF N5 (2) IS NUMERIC DISPLAY "N5 2 NUMERIC"
             ELSE DISPLAY "N5 2 NOT NUMERIC".
           IF N5 (3) IS NUMERIC DISPLAY "N5 3 NUMERIC"
             ELSE DISPLAY "N5 3 NOT NUMERIC".
           IF T6 (3) IS NUMERIC DISPLAY "T6 3 NUMERIC"
             ELSE DISPLAY "T6 3 NOT NUMERIC".
           IF T6 (4) IS NUMERIC DISPLAY "T6 4 NUMERIC"
             ELSE DISPLAY "T6 4 NOT NUMERIC".
           IF N7 IS NUMERIC DISPLAY "N7 NUMERIC"
             ELSE DISPLAY "N7 NOT NUMERIC".
           IF N9 (1) IS NUMERIC DISPLAY "N9 1 NUMERIC"
             ELSE DISPLAY "N9 1 NOT NUMERIC".
           IF N9 (2) IS NUMERIC DISPLAY "N9 2 NUMERIC"
             ELSE DISPLAY "N9 2 NOT NUMERIC".
           IF NZ IS NUMERIC DISPLAY "NZ NUMERIC"
             ELSE DISPLAY "NZ NOT NUMERIC".
           ADD N5 (1) N5 (3) GIVING NZ.
           IF NZ = 68 DISPLAY "SUM 68" ELSE DISPLAY "SUM WRONG".
           CALL "PB8180C".
           CALL "PB8180C".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8180C IS INITIAL PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GC VALUE "B7".
          05 NC PIC 99.
       PROCEDURE DIVISION.
       C-PARA.
           IF NC IS NUMERIC DISPLAY "NC NUMERIC"
             ELSE DISPLAY "NC NOT NUMERIC".
           MOVE 77 TO NC.
           IF NC = 77 DISPLAY "NC 77"
             ELSE DISPLAY "NC WRONG".
           EXIT PROGRAM.
       END PROGRAM PB8180C.
       END PROGRAM PB8180N.
