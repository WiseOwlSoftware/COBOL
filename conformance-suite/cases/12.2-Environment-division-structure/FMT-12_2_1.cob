      *>--- conformance-case
      *> id: FMT-12_2_1
      *> rules: [FMT-12.2.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.2.1 (Environment division structure). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ENVDIV.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     DECIMAL-POINT IS COMMA.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01 WS-NUM PIC 9V99 VALUE 1,25.
001000 01 WS-ED  PIC 9,99.
001100 PROCEDURE DIVISION.
001200     MOVE WS-NUM TO WS-ED
001300     DISPLAY WS-ED
001400     DISPLAY "ENV OK"
001500     STOP RUN.
