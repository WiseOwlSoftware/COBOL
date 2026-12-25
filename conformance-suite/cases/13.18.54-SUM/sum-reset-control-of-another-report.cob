      *>--- conformance-case
      *> id: sum-reset-control-of-another-report
      *> rules: [SR-13.18.54.3-8, 2014-SR-13.18.54.2-8,
      *>    2002-SR-13.16.52.2-7, 1985-SR-XIII.3.19.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: sum-reset-control-of-another-report-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.19.3 SR4: "Data-name-2 must be one of the
      *> data-names specified in the CONTROL clause for this report."
      *> §2023:13.18.54.3 SR8: "Data-name-3 or FINAL shall be an
      *> operand of the CONTROL clause of the current report
      *> description."
      *> K2 is a control, but of the report R2; the SUM clause is in
      *> R1, whose controls are FINAL and K1. The control resets on
      *> FINAL. Fails if the name is looked for among the controls of
      *> all reports.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  K1 PIC X VALUE "A".
       01  K2 PIC X VALUE "B".
       01  WS-A PIC 99 VALUE 7.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL K1.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  TYPE CF K1 LINE PLUS 1.
<<         02  COLUMN 1 PIC 999 SUM WS-A RESET ON K2.
       RD  R2 CONTROL IS K2.
       01  D2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  TYPE CF K2 LINE PLUS 1.
           02  COLUMN 1 PIC 999 SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
