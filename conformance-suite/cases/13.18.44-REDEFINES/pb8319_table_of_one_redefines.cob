      *>--- conformance-case
      *> id: pb8319_table_of_one_redefines
      *> rules: [1985-GR-VI.5.10.4-1, 1985-GR-VI.5.10.4-2, GR-13.18.44.4-1, GR-13.18.44.4-2,
      *>    2014-GR-13.18.44.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB8319: a table of one occurrence that redefines an
      *> elementary item of the same description.
      *>
      *> ISO 13.18.44.4 GR2: "the data-name associated with any of those data
      *> description entries may be used to reference that storage area"
      *> (1985: VI.5.10.4 GR2). TV (1) is the storage of V, whichever name a
      *> statement uses, for a literal, a data item or an index as subscript.
      *> Each line shows a store through one name read through the other.
      *>
      *>  4 123 + 1 through T4; 5 -12 + 1 through D4, read as C4;
      *>  6 -1.25 - 1 through R4, read as S4; 7 12.5 edited as ZZ9.9.
      *>  8, 9 the redefinition inside a table; 10, 11 a table of one in a
      *> table of one, and a second table of one over the same item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8319T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V3.
          05 V PIC XX VALUE "AB".
          05 TV REDEFINES V PIC XX OCCURS 1.
          05 W PIC X VALUE "w".
       01 V4.
          05 N4 PIC 9(3) VALUE 123.
          05 T4 REDEFINES N4 PIC 9(3) OCCURS 1.
          05 C4 PIC S9(4) COMP VALUE -12.
          05 D4 REDEFINES C4 PIC S9(4) COMP OCCURS 1 TIMES.
          05 S4 PIC S9(3)V99 VALUE -1.25.
          05 R4 REDEFINES S4 PIC S9(3)V99 OCCURS 1.
          05 E4 PIC ZZ9.9.
          05 F4 REDEFINES E4 PIC ZZ9.9 OCCURS 1.
          05 Z4 PIC X VALUE "z".
       01 V5.
          05 G5 OCCURS 2.
             10 V5A PIC XX.
             10 T5A REDEFINES V5A PIC XX OCCURS 1.
       01 V6.
          05 V6A PIC XX VALUE "KL".
          05 T6A REDEFINES V6A OCCURS 1.
             10 T6B PIC XX OCCURS 1.
          05 T6C REDEFINES V6A PIC XX OCCURS 1.
       01 V7.
          05 V7A PIC XX VALUE "MN".
          05 T7A REDEFINES V7A PIC XX OCCURS 1 INDEXED BY IX.
       01 I PIC 9 VALUE 1.
       01 SHOWN PIC -9(4).99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "1 " TV (1) TV (I).
           MOVE "CD" TO TV (I). DISPLAY "2 " V3 V.
           MOVE "EF" TO V. DISPLAY "3 " TV (1).
           ADD 1 TO T4 (1) D4 (I). MOVE N4 TO SHOWN.
           DISPLAY "4 " SHOWN.
           MOVE C4 TO SHOWN. DISPLAY "5 " SHOWN.
           SUBTRACT 1 FROM R4 (1). MOVE S4 TO SHOWN.
           DISPLAY "6 " SHOWN.
           MOVE 12.5 TO F4 (1). DISPLAY "7 " E4 F4 (I) Z4.
           MOVE "ABCD" TO V5. DISPLAY "8 " T5A (1 1) T5A (2 I).
           MOVE "xy" TO T5A (2 1). DISPLAY "9 " V5.
           DISPLAY "10 " T6B (1 1) T6C (1).
           MOVE "kl" TO T6B (1 I). DISPLAY "11 " V6A T6C (I).
           SET IX TO 1. DISPLAY "12 " T7A (IX).
           IF T7A (IX) = V7A DISPLAY "13 SAME".
           INSPECT TV (1) REPLACING ALL "E" BY "e".
           DISPLAY "14 " V3.
           STOP RUN.
