      *>--- conformance-case
      *> id: report-description-in-the-file-section-85
      *> rules: [1985-SR-IV.6.3.2.1-p2]
      *> flag: {kind: syntax, at: [85]}
      *> control: record-description-of-a-report-file-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:IV.6.3.2.1 p2: "Report description entries appear in a
      *> separate section of the Data Division, the Report Section."
      *> The entry for the report R1 and its report group directly
      *> follow the file description entry, in the File Section; the
      *> control has the header REPORT SECTION before them and is
      *> otherwise the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RPTREC-C.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS R1.
<<     RD  R1.
       01  DL TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
