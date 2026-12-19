      *>--- conformance-case
      *> id: SR-11_9_10_3-1
      *> rules: [SR-11.9.10.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.9.10.3 SR1 (INITIALIZE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. INITHEX.
000300 OPTIONS.
000400     INITIALIZE WORKING-STORAGE TO X"41".
000500 DATA DIVISION.
000600 WORKING-STORAGE SECTION.
000700 01  WS-A PIC X(3).
000800 01  WS-B PIC X(3) VALUE "XYZ".
000900 PROCEDURE DIVISION.
001000     IF WS-A = ALL X"41"
001100         DISPLAY "FILLED"
001200     ELSE
001300         DISPLAY "NOT FILLED"
001400     END-IF
001500     DISPLAY WS-B
001600     STOP RUN.
