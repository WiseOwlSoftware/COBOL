      *>--- conformance-case
      *> id: suite02-blank-when-zero-without-column
      *> rules: [2002-SR-13.13.2-15]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02_blank_when_zero_with_column
      *> source-format: fixed
      *>---
      *> §2002:13.13.2 SR15: "If BLANK WHEN ZERO or JUSTIFIED is
      *> specified, a COLUMN clause shall also be specified." The
      *> marked entry has BLANK WHEN ZERO and no COLUMN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02BWN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02BWNR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
<<         05  U PIC 9 SOURCE N BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
