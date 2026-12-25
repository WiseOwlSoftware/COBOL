      *>--- conformance-case
      *> id: fd-linage-on-a-report-file
      *> rules: [2002-SR-13.3.4.2-7, 2014-SR-13.4.4.2-7, SR-13.4.5.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: fd-linage-on-a-report-file-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR8: the file description entry of a report file is
      *> format 3, which has no LINAGE clause.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDRPLIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "fdrplin.rpt".
       DATA DIVISION.
       FILE SECTION.
<<     FD  RPF REPORT IS RPT LINAGE IS 20 LINES.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 60.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
