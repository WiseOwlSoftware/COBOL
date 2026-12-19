      *>--- conformance-case
      *> id: SR-8_3_3_2_3-5
      *> rules: [SR-8.3.3.2.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.2.3 SR5 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.3.3.2.3 SR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. HEXDIG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC X(8).
000600 PROCEDURE DIVISION.
000700     MOVE X"0123456789ABCDEF" TO WS-A
000800     IF WS-A = X"0123456789ABCDEF"
000900         DISPLAY "ALL HEX DIGITS ACCEPTED"
001000     ELSE
001100         DISPLAY "MISMATCH"
001200     END-IF
001300     STOP RUN.
