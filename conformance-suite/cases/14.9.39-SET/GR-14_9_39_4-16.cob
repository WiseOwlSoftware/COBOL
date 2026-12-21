      *>--- conformance-case
      *> id: GR-14_9_39_4-16
      *> rules: [GR-14.9.39.4-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.4 GR16 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.39.4 GR16) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SETPTR.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 X PIC X(5) VALUE "HELLO".
000600 01 P1 USAGE POINTER.
000700 01 P2 USAGE POINTER.
000800 01 B PIC X(5) BASED.
000900 PROCEDURE DIVISION.
001000     SET P1 P2 TO ADDRESS OF X
001100     IF P1 = P2
001200         DISPLAY "SAME"
001300     ELSE
001400         DISPLAY "DIFF"
001500     END-IF
001600     SET ADDRESS OF B TO P1
001700     DISPLAY B
001800     SET ADDRESS OF B TO P2
001900     DISPLAY B
002000     STOP RUN.
