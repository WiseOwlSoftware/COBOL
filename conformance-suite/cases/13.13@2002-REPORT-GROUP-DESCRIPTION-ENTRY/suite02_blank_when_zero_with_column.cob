      *>--- conformance-case
      *> id: suite02_blank_when_zero_with_column
      *> rules: [2002-SR-13.13.2-15]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.13.2 SR15: BLANK WHEN ZERO is legal in an entry
      *> that has a COLUMN clause. The control of
      *> suite02-blank-when-zero-without-column.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02BWC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02BWCR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05  U COLUMN 1 PIC 9 SOURCE N BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
