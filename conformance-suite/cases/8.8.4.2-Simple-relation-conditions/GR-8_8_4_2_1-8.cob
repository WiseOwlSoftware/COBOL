      *>--- conformance-case
      *> id: GR-8_8_4_2_1-8
      *> rules: [GR-8.8.4.2.1-8, 2014-SR-8.8.4.1.1-8, GR-8.8.4.2.13-2,
      *>    2002-SR-8.8.4.1.1-8, 2002-GR-8.8.4.1.1.10-2,
      *>    2014-GR-8.8.4.1.1.10-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.1 GR8 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The elements of TBW have four characters. Fails if a
      *> displacement in characters is compared, not the occurrence
      *> number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY IX1 IX2.
       01  TBW.
           05  EW PIC X(4) OCCURS 5 TIMES INDEXED BY IW.
       01  IDX1 USAGE INDEX.
       01  IDX2 USAGE INDEX.
       01  N    PIC 99 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX1 TO 3
           SET IX2 TO 2
           IF IX1 = 3
              DISPLAY "LIT-EQ"
           ELSE
              DISPLAY "LIT-NE"
           END-IF
           IF IX1 = N
              DISPLAY "ITEM-EQ"
           ELSE
              DISPLAY "ITEM-NE"
           END-IF
           IF IX1 > IX2
              DISPLAY "IX-GT"
           ELSE
              DISPLAY "IX-NOT-GT"
           END-IF
           IF IX2 < 4
              DISPLAY "LIT-LT"
           ELSE
              DISPLAY "LIT-NOT-LT"
           END-IF
           SET IDX1 TO IX1
           SET IDX2 TO IX2
           IF IDX1 = IX1
              DISPLAY "DATA-IX-EQ"
           ELSE
              DISPLAY "DATA-IX-NE"
           END-IF
           IF IDX1 NOT = IDX2
              DISPLAY "DATA-DATA-NE"
           ELSE
              DISPLAY "DATA-DATA-EQ"
           END-IF
           SET IDX2 TO IX1
           IF IDX1 = IDX2
              DISPLAY "DATA-DATA-EQ"
           ELSE
              DISPLAY "DATA-DATA-NE"
           END-IF
           SET IW TO 3
           IF IW = 3
              DISPLAY "WIDE-LIT-EQ"
           ELSE
              DISPLAY "WIDE-LIT-NE"
           END-IF
           IF IW = N
              DISPLAY "WIDE-ITEM-EQ"
           ELSE
              DISPLAY "WIDE-ITEM-NE"
           END-IF
           STOP RUN.
