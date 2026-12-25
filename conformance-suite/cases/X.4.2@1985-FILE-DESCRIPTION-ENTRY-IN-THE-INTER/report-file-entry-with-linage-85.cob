      *>--- conformance-case
      *> id: report-file-entry-with-linage-85
      *> rules: [1985-SR-X.4.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: report-file-entry-with-linage-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.4.2.3 SR3: "Format 3 is the file description entry for
      *> a report file", and that format has no LINAGE clause. The
      *> marked entry has the REPORT clause and a LINAGE clause. A
      *> compiler that takes every clause of format 1 in the entry of a
      *> report file accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609FDL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "m609fdl.rpt".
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
