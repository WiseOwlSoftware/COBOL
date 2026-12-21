      *>--- conformance-case
      *> id: FMT-14_9_5_2
      *> rules: [FMT-14.9.5.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.5.2 (CANCEL statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(4) VALUE "SUBP".
       PROCEDURE DIVISION.
           CALL "SUBP"
           CALL "SUBP"
           CANCEL "SUBP"
           CALL "SUBP"
           CANCEL WS-NAME
           CALL WS-NAME
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "COUNT " CNT-E
           GOBACK.
       END PROGRAM SUBP.
