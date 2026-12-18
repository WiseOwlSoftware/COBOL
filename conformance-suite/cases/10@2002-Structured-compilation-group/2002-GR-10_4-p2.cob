      *>--- conformance-case
      *> id: 2002-GR-10_4-p2
      *> rules: [2002-GR-10.4-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.4 p2 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "MAIN START"
           CALL "SUBP"
           DISPLAY "MAIN END"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "IN SUBP"
           GOBACK.
       END PROGRAM SUBP.
