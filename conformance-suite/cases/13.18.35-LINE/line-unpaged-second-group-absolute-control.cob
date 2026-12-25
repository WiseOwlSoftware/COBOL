      *>--- conformance-case
      *> id: line-unpaged-second-group-absolute-control
      *> rules: [2002-SR-13.16.33.2-5, 2014-SR-13.18.35.2-5,
      *>     SR-13.18.35.3-5, 1985-SR-XIII.3.15.3-5]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of line-unpaged-second-group-absolute: the same
      *> report with the LINE clause of its second group relative too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNUNP2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "LNUNP2C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
       01  D2 TYPE DE.
           03  LINE PLUS 5.
               05  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
