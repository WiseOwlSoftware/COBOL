      *>--- conformance-case
      *> id: fd-open-input-of-a-report-file
      *> rules: [2002-SR-13.3.4.2-8, 2014-SR-13.4.4.2-8, SR-13.4.5.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: fd-open-input-of-a-report-file-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR9: a report file is opened only with the OUTPUT or
      *> EXTEND phrase. The OPEN statement's own rule says the same.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDRPOPIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "fdrpopin.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 60.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         OPEN INPUT RPF
           CLOSE RPF
           DISPLAY "OK"
           STOP RUN.
