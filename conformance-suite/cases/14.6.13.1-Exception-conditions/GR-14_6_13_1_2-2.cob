      *>--- conformance-case
      *> id: GR-14_6_13_1_2-2
      *> rules: [GR-14.6.13.1.2-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.2 GR2 (Exception conditions). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "MAIN START"
           CALL "SUBPROG"
           DISPLAY "MAIN AFTER CALL"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB RUNNING"
           STOP RUN.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
