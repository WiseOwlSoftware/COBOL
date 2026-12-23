      *>--- conformance-case
      *> id: GR-14_9_39_4-5
      *> rules: [GR-14.9.39.4-5, GR-14.9.39.1-p1, GR-8.3.2.2.16-p1,
      *>    GR-8.4.4.1-p3, 2014-GR-8.3.1.1.1.16-p1, 2014-GR-12.3.6.3-2,
      *>    2014-GR-12.3.6.3-3, 2014-GR-14.9.35.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.4 GR5 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SWSET.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     SWITCH-1 IS SW1
000700         ON STATUS IS SW1-ON
000800         OFF STATUS IS SW1-OFF.
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     SET SW1 TO ON
001200     IF SW1-ON
001300         DISPLAY "ON-TRUE"
001400     ELSE
001500         DISPLAY "ON-FALSE"
001600     END-IF
001700     IF SW1-OFF
001800         DISPLAY "OFF-TRUE"
001900     ELSE
002000         DISPLAY "OFF-FALSE"
002100     END-IF
002200     SET SW1 TO OFF
002300     IF SW1-ON
002400         DISPLAY "ON-TRUE"
002500     ELSE
002600         DISPLAY "ON-FALSE"
002700     END-IF
002800     IF SW1-OFF
002900         DISPLAY "OFF-TRUE"
003000     ELSE
003100         DISPLAY "OFF-FALSE"
003200     END-IF
003300     STOP RUN.
