      *>--- conformance-case
      *> id: SR-14_9_18_3-8
      *> rules: [SR-14.9.18.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.18.3 SR8 (GOBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.18.3 SR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       PROCEDURE DIVISION.
           DISPLAY "MAIN START"
           CALL "SUBPG"
           DISPLAY "MAIN AFTER CALL"
           GOBACK.
       END PROGRAM MAINPG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       PROCEDURE DIVISION.
           DISPLAY "IN SUB"
           GOBACK WITH NORMAL STATUS "X"
           DISPLAY "NOT REACHED".
       END PROGRAM SUBPG.
