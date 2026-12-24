      *>--- conformance-case
      *> id: SR-14_9_39_3-26
      *> rules: [SR-14.9.39.3-26, 2014-FMT-12.3.6.1,
      *>    2014-SR-14.9.35.2-26]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR26 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SETLOC1.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     LOCALE MY-LOCALE IS SUITE-LOCALE.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  WS-FLAG PIC X VALUE "N".
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001200     SET LOCALE LC_ALL TO MY-LOCALE
001300     MOVE "Y" TO WS-FLAG
001400     DISPLAY "SET LOCALE DONE " WS-FLAG
001500     STOP RUN.
001600 END PROGRAM SETLOC1.
