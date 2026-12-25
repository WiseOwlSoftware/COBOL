      *>--- conformance-case
      *> id: rw85-counters-of-two-reports-ok
      *> rules: [1985-SR-XIII.3.5.5-3, 1985-SR-XIII.3.5.6-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of rw85-page-counter-of-no-report and rw85-line-
      *> counter-of-no-report: the program has two reports, and
      *> qualifies LINE-COUNTER and PAGE-COUNTER by the name of one in
      *> the Procedure Division. The first detail of R1 is on line 5 of
      *> page 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RQ00.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RQ00.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  WS-W       PIC 9(6).
       01  WS-W-X REDEFINES WS-W PIC X(6).
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES FIRST DETAIL 5.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       RD  R2 PAGE LIMIT 20 LINES FIRST DETAIL 9.
       01  DE-2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER OF R1 TO WS-W.
           DISPLAY "LINE-COUNTER " WS-W-X.
           MOVE PAGE-COUNTER OF R1 TO WS-W.
           DISPLAY "PAGE-COUNTER " WS-W-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
