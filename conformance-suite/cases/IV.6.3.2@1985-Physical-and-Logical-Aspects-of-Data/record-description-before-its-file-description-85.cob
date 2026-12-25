      *>--- conformance-case
      *> id: record-description-before-its-file-description-85
      *> rules: [1985-SR-IV.6.3.2.1-p2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: record-description-before-its-file-description-85-control
      *>---
      *> §1985:IV.6.3.2.1 p2: "Record description entries are written
      *> immediately following the file description entry." The record
      *> description entry of the marked line stands before the file
      *> description entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECFIRST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RECFIRST.TMP".
       DATA DIVISION.
       FILE SECTION.
<<     01  F1-REC PIC X(10).
       FD  F1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
