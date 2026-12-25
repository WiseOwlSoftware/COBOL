      *>--- conformance-case
      *> id: value-literal-fits-report-item-ok
      *> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4, SR-13.18.63.3-5,
      *>    2014-SR-13.18.63.2-5, 2002-SR-13.16.61.2-5,
      *>    SR-13.18.63.3-7, SR-13.18.63.3-3, 2014-SR-13.18.63.2-3,
      *>    2002-SR-13.16.61.2-3, SR-13.18.63.3-2,
      *>    2014-SR-13.18.63.2-2, 2002-SR-13.16.61.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of value-signed-literal-unsigned-report-item,
      *> value-numeric-literal-alphanumeric-report-item,
      *> value-nonnumeric-literal-numeric-report-item,
      *> value-alphanumeric-literal-national-report-item and
      *> value-national-literal-edited-report-item: each literal fits
      *> its item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VCC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "A10VCC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC XX VALUE "12".
           05  COLUMN 4 PIC N(3) VALUE N"ABC".
           05  COLUMN 12 PIC ZZ9 USAGE DISPLAY VALUE "  1".
           05  COLUMN 20 PIC S9 VALUE +5.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
