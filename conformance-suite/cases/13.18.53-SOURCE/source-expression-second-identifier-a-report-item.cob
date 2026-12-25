      *>--- conformance-case
      *> id: source-expression-second-identifier-a-report-item
      *> rules: [2002-SR-13.16.51.2-4, 2014-SR-13.18.53.2-4,
      *>    SR-13.18.53.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: source-lists-of-working-storage-items
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.53.3 SR4: "If identifier-1 specifies a report section
      *> item, it shall be a report counter identifier or a sum counter
      *> defined in the current report. This same Syntax rule applies to any
      *> identifier appearing in arithmetic-expression-1."
      *> PI, the second identifier of the expression, is a printable item, no
      *> counter. Fails if only the first identifier is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCEXPI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "SRCEXPI.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 6.
       01  AL PIC A(3) VALUE "ABC".
       REPORT SECTION.
       RD  R1.
       01  TYPE DE LINE PLUS 1.
           03  PI COLUMN 1 PIC 9 VALUE 1.
           03  COLUMNS ARE 5 9 PIC 9(3) SOURCES ARE N M.
<<         03  COLUMN 13 PIC 9(4) SOURCE IS N + PI.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
