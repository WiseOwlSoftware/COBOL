      *>--- conformance-case
      *> id: 2002-SR-12_2_5_2-3
      *> rules: [2002-SR-12.2.5.2-3]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.2 SR3 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Format: CHARACTER CLASSIFICATION {IS locale-phrase-1
      *> [locale-phrase-2] | FOR ALPHANUMERIC IS locale-phrase-1}; 'IS
      *> LOC-1 FOR ALPHANUMERIC' fits neither; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. OCLOC.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 OBJECT-COMPUTER.
000600     CHARACTER CLASSIFICATION FOR ALPHANUMERIC IS LOC-1.
000700 SPECIAL-NAMES.
000800     LOCALE LOC-1 IS "C".
000900 DATA DIVISION.
001000 WORKING-STORAGE SECTION.
001100 01 WS-NUM PIC X(3) VALUE "123".
001200 01 WS-TXT PIC X(3) VALUE "1A3".
001300 PROCEDURE DIVISION.
001400 MAIN-PARA.
001500     IF WS-NUM IS NUMERIC
001600         DISPLAY "NUM OK"
001700     ELSE
001800         DISPLAY "NUM BAD"
001900     END-IF
002000     IF WS-TXT IS NUMERIC
002100         DISPLAY "TXT BAD"
002200     ELSE
002300         DISPLAY "TXT OK"
002400     END-IF
002500     STOP RUN.
