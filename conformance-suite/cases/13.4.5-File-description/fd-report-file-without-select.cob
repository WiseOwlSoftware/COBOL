      *>--- conformance-case
      *> id: fd-report-file-without-select
      *> rules: [SR-13.4.5.3-1, 2014-SR-13.4.4.2-1,
      *>    2002-SR-13.3.4.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: fd-report-file-without-select-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR1, for ALL FORMATS: "File-name-1 shall be
      *> specified in a file control entry." F9 is a report file
      *> (format 3) and has none. Fails if the entry is looked for only
      *> when the file has record descriptions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16FRS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A16FRS1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
<<     FD  F9 REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
