      *>--- conformance-case
      *> id: 2002-GR-12_2_6_3-4
      *> rules: [2002-GR-12.2.6.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.3 GR4 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: For an external switch such as SWITCH-1, is its
      *> scope the program or the run unit, i.e. does a SET to ON in a
      *> called program change the status the caller sees? The
      *> implementor chooses. Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EXTSW.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     SWITCH-1 IS SW1
000700         ON STATUS IS SW1-ON
000800         OFF STATUS IS SW1-OFF.
000900 DATA DIVISION.
001000 WORKING-STORAGE SECTION.
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
001300     SET SW1 TO ON
001400     IF SW1-ON
001500         DISPLAY "ON"
001600     ELSE
001700         DISPLAY "NOT ON"
001800     END-IF
001900     IF SW1-OFF
002000         DISPLAY "OFF"
002100     ELSE
002200         DISPLAY "NOT OFF"
002300     END-IF
002400     SET SW1 TO OFF
002500     IF SW1-ON
002600         DISPLAY "ON"
002700     ELSE
002800         DISPLAY "NOT ON"
002900     END-IF
003000     IF SW1-OFF
003100         DISPLAY "OFF"
003200     ELSE
003300         DISPLAY "NOT OFF"
003400     END-IF
003500     STOP RUN.
