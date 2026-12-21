      *>--- conformance-case
      *> id: SR-8_3_2_2-L3_4
      *> rules: [SR-8.3.2.2-L3.4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 SRL3.4 (COBOL words). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBPROG"
           CALL "SUBPROG"
           CANCEL "SUBPROG"
           CALL "SUBPROG"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "CNT=" CNT-E
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
