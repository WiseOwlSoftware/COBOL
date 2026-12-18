      *>--- conformance-case
      *> id: 2002-SR-14_5_12_1-p7-legal
      *> rules: [2002-SR-14.5.12.1-p7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1 p7 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 >>TURN EC-USER-MY_ERR CHECKING ON
000200 IDENTIFICATION DIVISION.
000300 PROGRAM-ID. USREXC.
000400 PROCEDURE DIVISION.
000500 DECLARATIVES.
000600 USER-ERR SECTION.
000700     USE AFTER EXCEPTION CONDITION EC-USER-MY_ERR.
000800 USER-ERR-PARA.
000900     DISPLAY "IN HANDLER".
001000 END DECLARATIVES.
001100 MAIN-SEC SECTION.
001200 MAIN-PARA.
001300     DISPLAY "BEFORE RAISE"
001400     RAISE EXCEPTION EC-USER-MY_ERR
001500     DISPLAY "AFTER RAISE"
001600     STOP RUN.
