      *>--- conformance-case
      *> id: 2002-FMT-10_5_1
      *> rules: [2002-FMT-10.5.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.5.1 (COBOL compilation group). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * COMPILATION GROUP: TWO PROGRAM-DEFINITIONS, ONE NESTED
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           DISPLAY "MAIN START"
           CALL "SUBPROG"
           CALL "NESTED1"
           DISPLAY "MAIN END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NESTED1.
       PROCEDURE DIVISION.
           DISPLAY "IN NESTED1"
           GOBACK.
       END PROGRAM NESTED1.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBPROG"
           GOBACK.
       END PROGRAM SUBPROG.
