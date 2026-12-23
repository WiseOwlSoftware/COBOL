      *>--- conformance-case
      *> id: GR-11_10_4-3
      *> rules: [GR-11.10.4-3, GR-8.6.4-p5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:11.10.4 GR3 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBPROG"
           CALL "SUBPROG"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 1.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "CNT=" CNT-E
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
