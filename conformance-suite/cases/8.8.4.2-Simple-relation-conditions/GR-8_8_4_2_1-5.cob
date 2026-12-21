      *>--- conformance-case
      *> id: GR-8_8_4_2_1-5
      *> rules: [GR-8.8.4.2.1-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.1 GR5 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. NATCMP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 N1 PIC N(3) VALUE N"ABC".
000600 01 N2 PIC N(6) VALUE N"ABC".
000700 01 N3 PIC N(3) VALUE N"ABD".
000800 PROCEDURE DIVISION.
000900     IF N1 = N2
001000         DISPLAY "EQ1"
001100     ELSE
001200         DISPLAY "NE1"
001300     END-IF
001400     IF N1 = N3
001500         DISPLAY "EQ2"
001600     ELSE
001700         DISPLAY "NE2"
001800     END-IF
001900     IF N2 = N"ABC"
002000         DISPLAY "EQ3"
002100     ELSE
002200         DISPLAY "NE3"
002300     END-IF
002400     STOP RUN.
