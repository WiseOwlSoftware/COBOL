      *>--- conformance-case
      *> id: suite14_report_literal_without_picture
      *> rules: [SR-13.15.3-14, 2014-SR-13.15.2-14]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.15.2 SR14: "The PICTURE clause may be omitted for an
      *> elementary item when an alphanumeric, boolean or national
      *> literal that is not a zero-length literal is specified in the
      *> VALUE clause."
      *> An elementary printable item with an alphanumeric literal in
      *> its VALUE clause needs no PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WBK92S7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "WBK92S7R".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           TERMINATE R1
           CLOSE PRT
           DISPLAY "DONE"
           STOP RUN.
