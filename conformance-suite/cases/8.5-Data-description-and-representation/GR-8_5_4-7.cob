      *>--- conformance-case
      *> id: GR-8_5_4-7
      *> rules: [GR-8.5.4-7, GR-8.5.4-p1, 2014-GR-8.5.4-7]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:8.5.4 GR7 (Data description and representation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ZLGRP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 GRP.
000600    05 TBL OCCURS DYNAMIC CAPACITY IN TBL-CAP.
000700       10 ELEM PIC X(4).
000800 01 W-CAP PIC 9.
000900 01 W-LEN PIC 9(4).
       01  W-CAP-E PIC X.
       01  W-LEN-E PIC ZZZ9.
001000 PROCEDURE DIVISION.
001100     MOVE TBL-CAP TO W-CAP
           MOVE W-CAP TO W-CAP-E
001200     DISPLAY "CAP " W-CAP-E
001300     MOVE FUNCTION LENGTH(GRP) TO W-LEN
           MOVE W-LEN TO W-LEN-E
001400     DISPLAY "LEN " W-LEN-E
001500     STOP RUN.
