      *>--- conformance-case
      *> id: value-numeric-literal-alphanumeric-report-item
      *> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-literal-fits-report-item-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR4 and §2014:13.18.63.2 SR4: "If the item is
      *> of class alphabetic or alphanumeric, literals in the VALUE
      *> clause shall be alphanumeric literals." §2023:13.18.63.3 SR4
      *> says it of the categories. The rule is one of all formats.
      *> Here format 4: the literal of the alphanumeric printable item
      *> is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VC1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "A10VC1.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         05  COLUMN 1 PIC XX VALUE 12.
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
