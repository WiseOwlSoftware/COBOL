      *>--- conformance-case
      *> id: r85-report-sign-clause-on-an-alphanumeric-item
      *> rules: [1985-SR-XIII.3.17.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control:
      *>    r85-report-sign-clause-on-an-alphanumeric-item-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.17.3 SR1: "The SIGN clause may be specified only
      *> for a numeric data description entry whose PICTURE contains the
      *> character 'S'." The entry is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H13.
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
<<         02  COLUMN 1 PIC X(3) SOURCE X SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
