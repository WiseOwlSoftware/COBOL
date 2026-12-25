      *>--- conformance-case
      *> id: GR-8_8_4_2_13-3
      *> rules: [GR-8.8.4.2.13-3, 2014-GR-8.8.4.1.1.10-3, GR-14.9.39.4-2, 2014-GR-14.9.35.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.13 GR3 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 ID1 USAGE INDEX.
       01 ID2 USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3
           SET ID1 TO IX
           IF IX = ID1
              DISPLAY "EQ1"
           ELSE
              DISPLAY "NE1"
           END-IF
           SET ID2 TO ID1
           IF ID1 = ID2
              DISPLAY "EQ2"
           ELSE
              DISPLAY "NE2"
           END-IF
           SET IX UP BY 1
           IF IX = ID1
              DISPLAY "EQ3"
           ELSE
              DISPLAY "NE3"
           END-IF
           SET ID2 TO IX
           IF ID2 = ID1
              DISPLAY "EQ4"
           ELSE
              DISPLAY "NE4"
           END-IF
           STOP RUN.
