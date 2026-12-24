      *>--- conformance-case
      *> id: suite14-report-zero-length-literal-without-picture
      *> rules: [SR-13.15.3-14, 2014-SR-13.15.2-14]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_report_literal_without_picture
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.15.2 SR14: "that is not a zero-length literal is
      *> specified in the VALUE clause"
      *> The literal of the VALUE clause is a zero-length literal, so
      *> the PICTURE clause may not be omitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1L5ZCX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "W1L5ZCX3R".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
<<             05  COLUMN 1 VALUE "".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           TERMINATE R1
           CLOSE PRT
           DISPLAY "DONE"
           STOP RUN.
