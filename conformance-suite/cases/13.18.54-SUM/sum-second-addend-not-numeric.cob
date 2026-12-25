      *>--- conformance-case
      *> id: sum-second-addend-not-numeric
      *> rules: [2002-SR-13.16.52.2-4,
      *>    2014-SR-13.18.54.2-5, SR-13.18.54.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sum-two-numeric-addends
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR5: "If the addend is identifier-1, it shall
      *> specify a numeric data item not defined in the report section."
      *> WS-N, the first addend, is numeric; WS-TXT, the second, is
      *> alphanumeric. Fails if only the first addend is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMSCND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "SUMSCND.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 99 VALUE 5.
       01  WS-TXT PIC X(4) VALUE "1234".
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01  TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "D=".
       01  TYPE CF FINAL LINE PLUS 1.
<<         03  COLUMN 7 PIC 9(5) SUM WS-N WS-TXT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
