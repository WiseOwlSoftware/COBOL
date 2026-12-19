      *>--- conformance-case
      *> id: SR-13_18_54_3-5
      *> rules: [SR-13.18.54.3-5]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.54.3 SR5 (SUM clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.54.4 GR7c) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMADD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMADDRP".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT         PIC 9(3) VALUE ZERO.
       01  WS-OUT         PIC 9(5) VALUE ZERO.
       01  WS-OUT-E PIC ZZZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1   PIC 9(3) SOURCE WS-AMT.
       01  FINAL-FOOT TYPE IS CONTROL FOOTING FINAL LINE PLUS 2.
           05 TOT COLUMN 1 PIC 9(5) SUM WS-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FINAL-SEC SECTION.
           USE BEFORE REPORTING FINAL-FOOT.
       FINAL-PARA.
           MOVE TOT TO WS-OUT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 10 TO WS-AMT
           GENERATE DET-LINE
           MOVE 20 TO WS-AMT
           GENERATE DET-LINE
           MOVE 30 TO WS-AMT
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY "TOTAL " WS-OUT-E
           DISPLAY "DONE"
           STOP RUN.
