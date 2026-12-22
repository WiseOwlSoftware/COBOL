      *>--- conformance-case
      *> id: pb7920-code-numeric-function
      *> rules: [SR-13.18.12.3-2, 2002-SR-13.16.12.2-2]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The refusal beside pb7920-code-function-identifier. ISO
      *> §2023:13.18.12.3 SR2: identifier-1 references an
      *> alphanumeric data item; FUNCTION ABS references a numeric
      *> one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920CR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb7920cr.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-B.
       REPORT SECTION.
       RD  R-B CODE IS FUNCTION ABS(1).
       01  D TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "1".
       PROCEDURE DIVISION.
           STOP RUN.
