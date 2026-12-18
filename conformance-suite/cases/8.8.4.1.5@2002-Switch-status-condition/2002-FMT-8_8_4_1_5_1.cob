      *>--- conformance-case
      *> id: 2002-FMT-8_8_4_1_5_1
      *> rules: [2002-FMT-8.8.4.1.5.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.5.1 (Switch-status condition). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Does ISO/IEC 1989:2002 define SWITCH-1 (or any
      *> switch-name) that a conforming program may use, and may SET
      *> change it at run time, or are both left to the implementor?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SWSTAT.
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
001300         DISPLAY "A ON TRUE"
001400     ELSE
001500         DISPLAY "A ON FALSE"
001600     END-IF
001700     IF SW1-OFF
001800         DISPLAY "A OFF TRUE"
001900     ELSE
002000         DISPLAY "A OFF FALSE"
002100     END-IF
002200     SET SW1 TO OFF
002300     IF SW1-ON
002400         DISPLAY "B ON TRUE"
002500     ELSE
002600         DISPLAY "B ON FALSE"
002700     END-IF
002800     IF NOT SW1-OFF
002900         DISPLAY "B NOT OFF TRUE"
003000     ELSE
003100         DISPLAY "B NOT OFF FALSE"
003200     END-IF
003300     STOP RUN.
