      *>--- conformance-case
      *> id: 2002-GR-13_16_52_3-6
      *> rules: [GR-13.18.54.4-6, 2002-GR-13.16.52.3-6,
      *>    2014-GR-13.18.54.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.3 GR6 (SUM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.54.4 GR6 keeps the rule: T2 adds the sum counter
      *> T1, T3 the operand of D-AMT. D-DEC prints one digit of its
      *> operand WS-DEC, 1.5; T4 adds the operand itself, three times:
      *> 4.5. Fails if a sum adds another value, such as the printed
      *> one (3.0).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMT.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-GRP PIC X.
       01  WS-AMT PIC 9.
       01  WS-DEC PIC 9V9 VALUE 1.5.
       01  WS-O2 PIC 999.
       01  WS-O3 PIC 999.
       01  WS-O2-E PIC ZZ9.
       01  WS-O3-E PIC ZZ9.
       01  WS-O4-E PIC 9.9.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL WS-GRP.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 D-AMT COLUMN 1 PIC 9 SOURCE WS-AMT.
           05 D-DEC COLUMN 5 PIC 9 SOURCE WS-DEC.
       01  GRP-FOOT TYPE CONTROL FOOTING WS-GRP LINE PLUS 1.
           05 T1 COLUMN 1 PIC 999 SUM WS-AMT.
       01  FIN-FOOT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 T2 COLUMN 1 PIC 999 SUM T1.
           05 T3 COLUMN 5 PIC 999 SUM D-AMT.
           05 T4 COLUMN 10 PIC 9.9 SUM D-DEC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FIN-USE SECTION.
           USE BEFORE REPORTING FIN-FOOT.
       FIN-PARA.
           MOVE T2 TO WS-O2.
           MOVE T3 TO WS-O3.
           MOVE WS-O2 TO WS-O2-E
           DISPLAY WS-O2-E.
           MOVE WS-O3 TO WS-O3-E
           DISPLAY WS-O3-E.
           MOVE T4 TO WS-O4-E.
           DISPLAY WS-O4-E.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE "A" TO WS-GRP.
           MOVE 1 TO WS-AMT.
           GENERATE DET.
           MOVE 2 TO WS-AMT.
           GENERATE DET.
           MOVE "B" TO WS-GRP.
           MOVE 3 TO WS-AMT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
