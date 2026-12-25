      *>--- conformance-case
      *> id: GR-13_6_4-1
      *> rules: [GR-13.6.4-1, GR-14.6.2.3.2-p1, 2014-GR-13.18.63-p1,
      *>    GR-8.6.4-p1, GR-13.6.4-2, 2014-GR-13.6.3-1,
      *>    2014-GR-8.6.3-p1, 2014-GR-14.6.2.1.2.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.6.4 GR1 (Local-storage section). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBP"
           CALL "SUBP"
           CALL "SUBP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CNT PIC 9 VALUE 0.
       01  WS-CNT-E PIC X.
       01  LS-CNT-E PIC X.
       LOCAL-STORAGE SECTION.
       01 LS-CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO WS-CNT
           ADD 1 TO LS-CNT
           MOVE WS-CNT TO WS-CNT-E
           MOVE LS-CNT TO LS-CNT-E
           DISPLAY "WS=" WS-CNT-E " LS=" LS-CNT-E
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
