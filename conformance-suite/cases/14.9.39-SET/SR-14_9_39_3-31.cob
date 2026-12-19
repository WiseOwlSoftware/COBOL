      *>--- conformance-case
      *> id: SR-14_9_39_3-31
      *> rules: [SR-14.9.39.3-31]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR31 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SETFFZ.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 N1 PIC 9(3).
000600 01 N2 PIC 9(3).
000700 01 N3 PIC 9V99.
000800 PROCEDURE DIVISION.
000900     SET N1 TO FARTHEST-FROM-ZERO
001000     SET N2 TO NEAREST-TO-ZERO
001100     SET N3 TO NEAREST-TO-ZERO
001200     DISPLAY N1
001300     DISPLAY N2
001400     DISPLAY N3
001500     STOP RUN.
