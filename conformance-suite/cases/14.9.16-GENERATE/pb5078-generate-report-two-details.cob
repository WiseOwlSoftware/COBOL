      *>--- conformance-case
      *> id: pb5078-generate-report-two-details
      *> rules: [1985-SR-XIII.4.3.3-2, SR-14.9.16.3-2,
      *>    1985-SR-XIII.3.20.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5078-generate-report-two-details-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII 4.3.3 SR2b: report-name-1 may be used only if the
      *> referenced report description contains not more than one detail
      *> report group. RPT has two. The control has one. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078FN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078FN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  DET2 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "MORE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
<<         GENERATE RPT.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
