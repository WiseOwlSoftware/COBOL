      *>--- conformance-case
      *> id: 2002-GR-14_8_17_3-1
      *> rules: [2002-GR-14.8.17.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.17.3 GR1 (GOBACK statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE"
           CALL "SUBP"
           DISPLAY "AFTER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
           DISPLAY "IN SUB"
           GOBACK.
           DISPLAY "NOT REACHED".
       END PROGRAM SUBP.
       END PROGRAM MAINP.
