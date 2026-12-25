      *>--- conformance-case
      *> id: g85-padding-item-in-report-section-control
      *> rules: [1985-SR-VII.2.7.3-3]
      *> accept: [85]
      *> requires: [A.4.11, padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of g85-padding-item-in-report-section:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTESTDK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADOUT.DAT"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS PAD-ONE.
           SELECT RPT-FILE ASSIGN TO "PADRPT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  PAD-CHAR PIC XX VALUE "**".
       01  PAD-ONE PIC X VALUE "*".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 PAD-R COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
