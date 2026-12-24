      *>--- conformance-case
      *> id: 2002-GR-8_2-p13
      *> rules: [2002-GR-8.2-p13, 2014-GR-8.2-p13]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p13 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: 8.10
      *> lists context-sensitive words LC_NUMERIC and LC_MESSAGES
      *> (underscore) for the SET statement. LC-NUMERIC with a hyphen is
      *> no 2002 word, so the SET LOCALE statements are invalid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LOCNUM.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NUM  PIC 9(4)V99 VALUE 1234.5.
000600 01 WS-ED   PIC 9,999.99.
000700 01 WS-SUM  PIC 9(4)V99.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     SET LOCALE LC_NUMERIC TO USER-DEFAULT
001100     SET LOCALE LC_MESSAGES TO USER-DEFAULT
001200     MOVE WS-NUM TO WS-ED
001300     DISPLAY WS-ED
001400     COMPUTE WS-SUM = WS-NUM + 0.25
001500     MOVE WS-SUM TO WS-ED
001600     DISPLAY WS-ED
001700     SET LOCALE LC_NUMERIC TO SYSTEM-DEFAULT
001800     MOVE WS-NUM TO WS-ED
001900     DISPLAY WS-ED
002000     STOP RUN.
