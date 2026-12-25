      *>--- conformance-case
      *> id: value-national-literal-edited-report-item
      *> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: value-literal-fits-report-item-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR7: "If the item is of category
      *> numeric-edited and the literal is of class alphanumeric or
      *> national, the class of the literal shall conform to that of
      *> the data item". At 2014 the item is of class alphanumeric, and
      *> §2014:13.18.63.2 SR4 asks for alphanumeric literals. The item
      *> has USAGE DISPLAY, the literal is national. The rule is one of
      *> all formats.
      *> Here format 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VC3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "A10VC3.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC XX VALUE "12".
           05  COLUMN 4 PIC N(3) VALUE N"ABC".
<<         05  COLUMN 12 PIC ZZ9 USAGE DISPLAY VALUE N"  1".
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
