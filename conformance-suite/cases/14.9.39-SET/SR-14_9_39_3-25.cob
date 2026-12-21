      *>--- conformance-case
      *> id: SR-14_9_39_3-25
      *> rules: [SR-14.9.39.3-25]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR25 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.39.3 SR25) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SETUSRDF.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-PTR USAGE POINTER.
000600 01 WS-FLAG PIC X(4) VALUE "INIT".
000700 PROCEDURE DIVISION.
000800     SET WS-PTR TO LOCALE LC_ALL
000900     SET LOCALE USER-DEFAULT TO WS-PTR
001000     MOVE "DONE" TO WS-FLAG
001100     DISPLAY WS-FLAG
001200     STOP RUN.
