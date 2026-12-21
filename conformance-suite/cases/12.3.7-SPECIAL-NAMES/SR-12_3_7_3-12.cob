      *>--- conformance-case
      *> id: SR-12_3_7_3-12
      *> rules: [SR-12.3.7.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.7.3 SR12 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. THRUEQ.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     CLASS CLS-THROUGH IS "A" THROUGH "E"
000700     CLASS CLS-THRU IS "A" THRU "E".
000800 DATA DIVISION.
000900 WORKING-STORAGE SECTION.
001000 01 W-IN  PIC X(3) VALUE "ABE".
001100 01 W-OUT PIC X(3) VALUE "ABF".
001200 PROCEDURE DIVISION.
001300     IF W-IN IS CLS-THROUGH
001400         DISPLAY "THROUGH ABE YES"
001500     ELSE
001600         DISPLAY "THROUGH ABE NO"
001700     END-IF
001800     IF W-IN IS CLS-THRU
001900         DISPLAY "THRU ABE YES"
002000     ELSE
002100         DISPLAY "THRU ABE NO"
002200     END-IF
002300     IF W-OUT IS CLS-THROUGH
002400         DISPLAY "THROUGH ABF YES"
002500     ELSE
002600         DISPLAY "THROUGH ABF NO"
002700     END-IF
002800     IF W-OUT IS CLS-THRU
002900         DISPLAY "THRU ABF YES"
003000     ELSE
003100         DISPLAY "THRU ABF NO"
003200     END-IF
003300     STOP RUN.
