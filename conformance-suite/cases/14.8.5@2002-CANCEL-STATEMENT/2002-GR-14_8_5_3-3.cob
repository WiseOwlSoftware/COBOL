      *>--- conformance-case
      *> id: 2002-GR-14_8_5_3-3
      *> rules: [GR-14.9.5.4-3, 2002-GR-14.8.5.3-3,
      *>     2014-GR-14.9.5.3-3, GR-14.9.5.4-6, 2002-GR-14.8.5.3-6,
      *>    2014-GR-14.9.5.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.5.4 GR3 is the same rule in 2023. Fails if the CALL
      *> after the CANCEL finds the counter of the calls before it
      *> (prints 3).
      *> §2002:14.8.5.3 GR3 (CANCEL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBPROG"
           CALL "SUBPROG"
           CANCEL "SUBPROG"
           CALL "SUBPROG"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           GOBACK.
       END PROGRAM SUBPROG.
