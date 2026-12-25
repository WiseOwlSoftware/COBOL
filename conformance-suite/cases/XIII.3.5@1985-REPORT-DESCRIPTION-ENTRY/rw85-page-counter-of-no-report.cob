      *>--- conformance-case
      *> id: rw85-page-counter-of-no-report
      *> rules: [1985-SR-XIII.3.5.5-3, 1985-SR-IV.4.3.8.1-L2.10]
      *> flag: {kind: syntax, at: [85]}
      *> control: rw85-counters-of-two-reports-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.5.5 SR3: "If more than one PAGE-COUNTER exists in
      *> a program, PAGE-COUNTER must be qualified by a report-name
      *> whenever it is referenced in the Procedure Division." The
      *> program has two reports. Fails if the marked line is accepted
      *> in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RQ01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RQ01.TXT".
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
<<         MOVE PAGE-COUNTER TO WS-W.
           DISPLAY "PAGE-COUNTER " WS-W-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
