*>--- conformance-case
*> id: pb1059-column-beyond-page-width
*> rules: [SR-13.18.14.3-6, 2014-SR-13.18.14.2-6,
*>    2002-SR-13.16.14.2-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1059-column-beyond-page-width-ok
*> requires: [A.4.11]
*> source-format: free
*>---
      *> §2023:13.18.14.3 SR6: "Neither integer-1 nor integer-2 shall
      *> exceed the page width." (§2014:13.18.14.2 SR6 and
      *> §2002:13.16.14.2 SR6 say the same.)
      *> Column 25 of a 20-column page. An item that starts past the page
      *> width also ends past it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1059N2.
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
           03  COLUMN 25 PIC X(2) VALUE "AB". *> <<
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
