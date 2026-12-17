      *>--- conformance-case
      *> id: 2002-GR-10_1-p4
      *> rules: [2002-GR-10.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.1 p4 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           DISPLAY "MAIN START"
           CALL "SUBPROG"
           DISPLAY "MAIN END"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBPROG"
           GOBACK.
       END PROGRAM SUBPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OTHERPRG.
       PROCEDURE DIVISION.
           DISPLAY "UNRELATED"
           GOBACK.
       END PROGRAM OTHERPRG.
