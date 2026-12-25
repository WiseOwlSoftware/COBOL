      *>--- conformance-case
      *> id: record-description-of-a-report-file-85
      *> rules: [1985-SR-IV.6.3.2.1-p2]
      *> source-format: fixed
      *> requires: [A.4.11]
      *> flag: {kind: syntax, at: [85], conflict: "a report file and a
      *>    record description entry of it"}
      *> control: record-description-of-a-report-file-85-control
      *>---
      *> §1985:IV.6.3.2.1 p2: "When the file description entry
      *> specifies a file to be used as a report writer output file, no
      *> record description entries are permitted for that file."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RPTREC.TMP".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 REPORT IS R1.
<<     01  F1-REC PIC X(10).
       REPORT SECTION.
       RD  R1.
       01  DL TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
