*>--- conformance-case
*> id: pb1059-column-beyond-page-width-ok
*> rules: [SR-13.18.14.3-6, 2014-SR-13.18.14.2-6,
*>    2002-SR-13.16.14.2-6]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
      *> The control of pb1059-column-beyond-page-width: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C226619240.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1059N2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES 20 COLUMNS.
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 5 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
