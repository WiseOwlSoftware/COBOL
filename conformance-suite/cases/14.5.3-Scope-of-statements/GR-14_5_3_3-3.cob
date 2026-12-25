      *>--- conformance-case
      *> id: GR-14_5_3_3-3
      *> rules: [GR-14.5.3.3-3, GR-14.5.1-p5, 2014-GR-14.5.2.2-3,
      *>    2014-GR-14.5-p5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.5.3.3 GR3 (Scope of statements). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SCOPEPER.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC 9 VALUE 1.
000600 01 WS-B PIC 9 VALUE 2.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     IF WS-A = 1
001000         DISPLAY "A IS ONE"
001100     ELSE
001200         DISPLAY "A NOT ONE".
001300     DISPLAY "AFTER FIRST PERIOD".
001400     IF WS-B = 1
001500         DISPLAY "B IS ONE".
001600     DISPLAY "AFTER SECOND PERIOD".
001700     STOP RUN.
