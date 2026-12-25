      *>--- conformance-case
      *> id: SR-13_18_57_3-16
      *> rules: [SR-13.18.57.3-16, 2014-SR-13.18.57.2-16, SR-13.18.57.3-15,
      *>    2014-SR-13.18.57.2-15]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR16 (TYPE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.57.3 SR16) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NODETAIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS SUMMARY-RPT.
       WORKING-STORAGE SECTION.
       01  WS-I PIC 9 VALUE 0.
       01  WS-I-E PIC X.
       REPORT SECTION.
       RD  SUMMARY-RPT
           CONTROL IS FINAL.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "TOTAL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE SUMMARY-RPT
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
               GENERATE SUMMARY-RPT
           END-PERFORM
           TERMINATE SUMMARY-RPT
           CLOSE RPT-FILE
           MOVE WS-I TO WS-I-E
           DISPLAY "GENERATED " WS-I-E
           DISPLAY "REPORT DONE"
           STOP RUN.
