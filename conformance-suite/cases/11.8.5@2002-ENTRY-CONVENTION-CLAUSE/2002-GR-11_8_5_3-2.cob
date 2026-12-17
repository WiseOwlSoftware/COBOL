      *>--- conformance-case
      *> id: 2002-GR-11_8_5_3-2
      *> rules: [2002-GR-11.8.5.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.5.3 GR2 (ENTRY-CONVENTION clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBPROG"
           DISPLAY "MAIN DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. subprog.
       PROCEDURE DIVISION.
           DISPLAY "SUB CALLED"
           EXIT PROGRAM.
       END PROGRAM subprog.
