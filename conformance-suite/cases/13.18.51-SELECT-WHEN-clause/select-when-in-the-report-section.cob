      *>--- conformance-case
      *> id: select-when-in-the-report-section
      *> rules: [2002-SR-13.16.49.2-1, 2014-SR-13.18.51.2-1,
      *>    SR-13.18.51.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: select-when-in-the-report-section-ok
      *> requires: [A.4.8, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.51.3 SR1: a SELECT WHEN clause is specified only in the
      *> file, linkage, local-storage or working-storage section.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWRPSEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "swrpsec.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  C PIC X VALUE "A".
           88  C-A VALUE "A".
       REPORT SECTION.
       RD  RPT PAGE LIMIT 60.
<<     01  DL TYPE DE LINE PLUS 1 SELECT WHEN C-A.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
