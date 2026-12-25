*>--- conformance-case
*> id: pb1059-column-beyond-assumed-page-width-control
*> rules: [SR-13.18.14.3-6, GR-13.18.39.4-5, 2014-SR-13.18.14.2-6,
*>    2014-GR-13.18.39.3-5, 2002-SR-13.16.14.2-6,
*>    2002-GR-13.16.37.3-5]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
      *> The control of pb1059-column-beyond-assumed-page-width: 13.18.39.4 GR5
      *> assumes a page width of 999, and the item ends in column 999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1059N3C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1059N3C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES.
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 998 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
