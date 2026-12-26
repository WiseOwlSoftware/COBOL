      *>--- conformance-case
      *> id: GR-14_6_2_3_2-L2_2
      *> rules: [GR-14.6.2.3.2-L2.2, GR-14.6.2.3.2-p3, GR-14.6.2.3.1-p1,
      *>    2014-GR-13.18.63.3-4, 2014-GR-14.6.2.1.2.1-L2.1,
      *>    2014-GR-13.18.63-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.3.2 GRL2.2 (Initial and last-used states of data).
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. INITST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NUM PIC 9(3) VALUE 42.
000600 01 WS-TXT PIC X(5) VALUE "ABC".
000700 01 WS-GRP.
000800    05 WS-A PIC X(2) VALUE "PQ".
000900    05 WS-B PIC 9(2) VALUE 5.
       01  WS-NUM-E PIC ZZ9.
       01  LS-NUM-E PIC ZZZ9.
001000 LOCAL-STORAGE SECTION.
001100 01 LS-NUM PIC 9(4) VALUE 123.
001200 01 LS-TXT PIC X(3) VALUE ALL "Z".
001300 PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-NUM-E
001400     DISPLAY WS-NUM-E
001500     DISPLAY "[" WS-TXT "]"
001600     DISPLAY WS-GRP
           MOVE LS-NUM TO LS-NUM-E
001700     DISPLAY LS-NUM-E
001800     DISPLAY LS-TXT
001900     STOP RUN.
