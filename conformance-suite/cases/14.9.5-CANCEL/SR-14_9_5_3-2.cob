      *>--- conformance-case
      *> id: SR-14_9_5_3-2
      *> rules: [SR-14.9.5.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.5.3 SR2 (CANCEL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.5.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBP"
           CANCEL "SUBP"
           DISPLAY "CANCELLED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBP"
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
