      *>--- conformance-case
      *> id: value-alphanumeric-literal-national-report-item
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-literal-fits-report-item-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR5 and §2014:13.18.63.2 SR5: "If the item is
      *> of class national, literals in the VALUE clause shall be
      *> national literals." §2023:13.18.63.3 SR5 says it of the
      *> categories. The rule is one of all formats.
      *> Here format 4: the literal of the national printable item is
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VC2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "A10VC2.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC XX VALUE "12".
<<         05  COLUMN 4 PIC N(3) VALUE "ABC".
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
