      *>--- conformance-case
      *> id: report-item-picture-in-order
      *> rules: [GR-13.15.4-2, 2014-GR-13.15.3-2, 2002-GR-13.13.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of report-item-picture-out-of-order: the symbols Z
      *> precede the symbol 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12PICC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M12PICC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9(3) VALUE 123.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC ZZ9 SOURCE WN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
