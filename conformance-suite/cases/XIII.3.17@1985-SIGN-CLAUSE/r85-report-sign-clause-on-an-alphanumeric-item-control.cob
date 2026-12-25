      *>--- conformance-case
      *> id: r85-report-sign-clause-on-an-alphanumeric-item-control
      *> rules: [1985-SR-XIII.3.17.3-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of r85-report-sign-clause-on-an-alphanumeric-item:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H13C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC S99 VALUE 1.
       01  X PIC X(3) VALUE "ABC".
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC S99 SOURCE N SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
