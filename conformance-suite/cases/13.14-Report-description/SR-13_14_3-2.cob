      *>--- conformance-case
      *> id: SR-13_14_3-2
      *> rules: [SR-13.14.3-2]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.14.3 SR2 (Report description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDORDER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS ORDER-RPT.
       WORKING-STORAGE SECTION.
       01  WS-NAME      PIC X(5) VALUE "ALPHA".
       01  WS-PAGE      PIC 9.
       01  WS-PAGE-E PIC X.
       REPORT SECTION.
       RD  ORDER-RPT
           PAGE LIMIT IS 20 LINES
               HEADING 1
               FIRST DETAIL 3
               LAST DETAIL 18
           CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) SOURCE WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE ORDER-RPT
           GENERATE DET-LINE
           MOVE "BETA " TO WS-NAME
           GENERATE DET-LINE
           MOVE PAGE-COUNTER OF ORDER-RPT TO WS-PAGE
           MOVE WS-PAGE TO WS-PAGE-E
           DISPLAY "PAGE " WS-PAGE-E
           TERMINATE ORDER-RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
