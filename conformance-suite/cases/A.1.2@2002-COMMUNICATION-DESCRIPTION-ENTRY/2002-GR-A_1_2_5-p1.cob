      *>--- conformance-case
      *> id: 2002-GR-A_1_2_5-p1
      *> rules: [2002-GR-A.1.2.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.5 p1 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: For a format 2 CD, which error key
      *> value must data-name-4 hold after a given
      *> SEND/ENABLE/DISABLE/PURGE? The table lists only possible values
      *> and the actual one depends on the MCS state outside the
      *> program. Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ERRKEY.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-ERROR-KEY          PIC X VALUE '0'.
000600     88  ERR-NONE              VALUE '0'.
000700     88  ERR-DEST-UNKNOWN      VALUE '1'.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     IF ERR-NONE
001100         DISPLAY 'ERROR KEY 0'
001200     ELSE
001300         DISPLAY 'ERROR KEY OTHER'
001400     END-IF
001500     SET ERR-DEST-UNKNOWN TO TRUE
001600     DISPLAY 'ERROR KEY ' WS-ERROR-KEY
001700     STOP RUN.
