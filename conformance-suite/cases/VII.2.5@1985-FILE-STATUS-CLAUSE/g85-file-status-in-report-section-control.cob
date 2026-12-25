      *>--- conformance-case
      *> id: g85-file-status-in-report-section-control
      *> rules: [1985-SR-VII.2.5.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of g85-file-status-in-report-section:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTATDBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSTATDBK.DAT"
               FILE STATUS IS FS-GOOD.
           SELECT F2 ASSIGN TO "FSTATD2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 R1-A PIC X(2).
           05 FILLER PIC X(2).
       FD  F2 REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  FS-GOOD PIC XX.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 FS-BAD COLUMN 1 PIC XX VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           CLOSE F1.
           DISPLAY "DONE".
           STOP RUN.
