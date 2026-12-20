      *>--- conformance-case
      *> id: 2002-SR-A_2_2_2-2-legal
      *> rules: [2002-SR-A.2.2.2-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.2.2 SR2 (DISABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DISIOT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-FLAG             PIC X VALUE "N".
000600 COMMUNICATION SECTION.
000700 CD  CD-IO FOR I-O.
000800 01  CD-IO-REC.
000900     05  IO-MSG-DATE     PIC 9(6).
001000     05  IO-MSG-TIME     PIC 9(8).
001100     05  IO-SYM-TERM     PIC X(12).
001200     05  IO-TEXT-LEN     PIC 9(4).
001300     05  IO-END-KEY      PIC X.
001400     05  IO-STATUS-KEY   PIC XX.
001500 PROCEDURE DIVISION.
001600 MAIN-PARA.
001700     IF WS-FLAG = "Y"
001800         DISABLE I-O TERMINAL CD-IO
001900         DISPLAY "DISABLED"
002000     END-IF
002100     DISPLAY "OK"
002200     STOP RUN.
