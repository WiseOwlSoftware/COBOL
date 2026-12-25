      *>--- conformance-case
      *> id: value-national-edited-report-item-ok
      *> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5, SR-13.18.63.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> value-alphanumeric-literal-national-edited-report-item and of
      *> value-national-literal-too-long-for-edited-report-item: the
      *> literal of the item of usage national is national and has the
      *> three positions of the picture.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "N1VRC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC ZZ9 USAGE NATIONAL VALUE N" 10".
           05  COLUMN 6 PIC ZZ9 USAGE DISPLAY VALUE " 20".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
