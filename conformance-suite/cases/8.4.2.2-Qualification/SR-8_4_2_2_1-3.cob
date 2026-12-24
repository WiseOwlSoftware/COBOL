      *>--- conformance-case
      *> id: SR-8_4_2_2_1-3
      *> rules: [SR-8.4.2.2.1-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.1 SR3 (Qualification). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.4.2.2.1 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RPTV.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 9(3).
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R.
       01  DL1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 3 5 PIC 9 SOURCE K VARYING K FROM 1 BY 1.
       01  DL2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 3 5 PIC 9 SOURCE K VARYING K FROM 4 BY 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT
           INITIATE R
           GENERATE DL1
           GENERATE DL2
           MOVE LINE-COUNTER OF R TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LINE " WS-LC-E
           TERMINATE R
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
