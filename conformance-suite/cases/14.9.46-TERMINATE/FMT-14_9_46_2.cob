      *>--- conformance-case
      *> id: FMT-14_9_46_2
      *> rules: [FMT-14.9.46.2, DOC-A.4.11-24]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.46.2 (TERMINATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.46.4 GR3b) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "TERMT.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORTS ARE RPT-A RPT-B.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 0.
       01  WS-FA PIC X VALUE "N".
       01  WS-FB PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT-A CONTROL IS FINAL.
       01  DET-A TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  CF-A TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "END A".
       RD  RPT-B CONTROL IS FINAL.
       01  DET-B TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  CF-B TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "END B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DA SECTION.
           USE BEFORE REPORTING CF-A.
       DA-1.
           MOVE "Y" TO WS-FA.
       DB SECTION.
           USE BEFORE REPORTING CF-B.
       DB-1.
           MOVE "Y" TO WS-FB.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-A RPT-B
           MOVE 5 TO WS-AMT
           GENERATE DET-A
           MOVE 20 TO WS-AMT
           GENERATE DET-B
           TERMINATE RPT-A RPT-B
           DISPLAY "FA " WS-FA
           DISPLAY "FB " WS-FB
           CLOSE RPT-FILE
           STOP RUN.
