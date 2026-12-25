      *>--- conformance-case
      *> id: select-when-in-the-report-section-ok
      *> rules: [2002-SR-13.16.49.2-1, 2014-SR-13.18.51.2-1,
      *>    SR-13.18.51.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of select-when-in-the-report-section:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWRPSEC-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "SWRPSEC-C.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  C PIC X VALUE "A".
           88  C-A VALUE "A".
       REPORT SECTION.
       RD  RPT PAGE LIMIT 60.
       01  DL TYPE DE LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
