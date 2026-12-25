      *>--- conformance-case
      *> id: 2002-GR-14_8_5_3-7
      *> rules: [2002-GR-14.8.5.3-7, 2014-GR-14.9.5.3-7,
      *>    GR-14.9.5.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.5.3 GR7 (CANCEL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           CANCEL "SUBPROG"
           DISPLAY "AFTER FIRST CANCEL"
           CALL "SUBPROG"
           CALL "SUBPROG"
           CANCEL "SUBPROG"
           CANCEL "SUBPROG"
           DISPLAY "AFTER SECOND CANCEL"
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
       SUB-PARA.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "CNT " CNT-E
           GOBACK.
       END PROGRAM SUBPROG.
