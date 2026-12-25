      *>--- conformance-case
      *> id: GR-13_18_54_4-8
      *> rules: [GR-13.18.54.4-8, 2014-GR-13.18.54.3-8,
      *>    2002-GR-13.16.52.3-8, SR-13.18.54.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.4 GR8 (SUM clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.54.4 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMREP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMREP.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-ALL  PIC 9(4).
       01  W-E1   PIC 9(4).
       01  W-E2   PIC 9(4).
       01  W-E3   PIC 9(4).
       01  W-ALL-E PIC ZZZ9.
       01  W-E1-E PIC ZZZ9.
       01  W-E2-E PIC ZZZ9.
       01  W-E3-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET-LINE TYPE DETAIL LINE PLUS 1.
           05 DET-AMT COLUMN 1 6 11 PIC 9 VALUE 1.
       01  CF-FIN TYPE CONTROL FOOTING FINAL.
           03 LINE PLUS 1.
              05 TOT-ALL COLUMN 1 PIC 9(4) SUM DET-AMT.
           03 LINE PLUS 1.
              05 TOT-EACH COLUMN 1 6 11 PIC 9(4) SUM DET-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SHOW-SUMS SECTION.
           USE BEFORE REPORTING CF-FIN.
       SHOW-PARA.
           MOVE TOT-ALL TO W-ALL
           MOVE TOT-EACH(1) TO W-E1
           MOVE TOT-EACH(2) TO W-E2
           MOVE TOT-EACH(3) TO W-E3
           MOVE W-ALL TO W-ALL-E
           DISPLAY W-ALL-E
           MOVE W-E1 TO W-E1-E
           MOVE W-E2 TO W-E2-E
           MOVE W-E3 TO W-E3-E
           DISPLAY W-E1-E " " W-E2-E " " W-E3-E.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
