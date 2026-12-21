      *>--- conformance-case
      *> id: GR-14_2_3-12
      *> rules: [GR-14.2.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.2.3 GR12 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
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
       PROCEDURE DIVISION RAISING EC-SIZE.
           DISPLAY "IN SUBP"
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
