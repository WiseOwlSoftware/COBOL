      *>--- conformance-case
      *> id: GR-14_6_2_3_2-L2_2
      *> rules: [GR-14.6.2.3.2-L2.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
001000 LOCAL-STORAGE SECTION.
001100 01 LS-NUM PIC 9(4) VALUE 123.
001200 01 LS-TXT PIC X(3) VALUE ALL "Z".
001300 PROCEDURE DIVISION.
001400     DISPLAY WS-NUM
001500     DISPLAY "[" WS-TXT "]"
001600     DISPLAY WS-GRP
001700     DISPLAY LS-NUM
001800     DISPLAY LS-TXT
001900     STOP RUN.
