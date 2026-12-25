      *>--- conformance-case
      *> id: line-unpaged-second-group-absolute
      *> rules: [2002-SR-13.16.33.2-5, 2014-SR-13.18.35.2-5,
      *>     SR-13.18.35.3-5, 1985-SR-XIII.3.15.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: line-unpaged-second-group-absolute-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR5 "If the report is not divided into
      *> pages, all its LINE clauses shall be relative." The LINE
      *> clause of the first report group is relative, that of the
      *> second absolute.
      *> Fails if only the first LINE clause of the report is looked
      *> at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNUNP2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "LNUNP2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
       01  D2 TYPE DE.
<<         03  LINE 5.
               05  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
