      *>--- conformance-case
      *> id: SR-8_3_2_2-L3_3
      *> rules: [SR-8.3.2.2-L3.3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 SRL3.3 (COBOL words). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(2) VALUE 5.
       01  WS-VAL-E PIC Z9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-VAL
           MOVE WS-VAL TO WS-VAL-E
           DISPLAY "VAL=" WS-VAL-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-VAL PIC 9(2).
       PROCEDURE DIVISION USING LK-VAL.
           ADD 10 TO LK-VAL
           DISPLAY "IN SUBPROG"
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
