      *>--- conformance-case
      *> id: fd-constant-entry-under-report-file
      *> rules: [2002-SR-13.3.4.2-7, 2014-SR-13.4.4.2-7, SR-13.4.5.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: fd-report-file-without-entries
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR8 (§2002:13.3.4.2 SR7): no record description entry
      *> or constant entry shall be associated with the file description entry
      *> of a report file. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDRPTK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "fdrptk.rpt".
       DATA DIVISION.
       FILE SECTION.
<<     FD  RPF REPORT IS RPT.
       01  K CONSTANT AS 5.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 60.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
