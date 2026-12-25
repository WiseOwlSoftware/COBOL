      *>--- conformance-case
      *> id: value-nonnumeric-literal-numeric-report-item
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-literal-fits-report-item-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR2 (§2014:13.18.63.2 SR2, §2002:13.16.61.2
      *> SR2), for all formats: "If the category of the subject of the
      *> entry is numeric, all literals in the VALUE clause shall be
      *> numeric". Here format 4: the literal of the numeric printable
      *> item is alphanumeric. Fails if the literals outside the report
      *> section alone are compared with the category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VC5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "A10VC5.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC XX VALUE "12".
           05  COLUMN 4 PIC N(3) VALUE N"ABC".
           05  COLUMN 12 PIC ZZ9 USAGE DISPLAY VALUE "  1".
<<         05  COLUMN 20 PIC S9 VALUE "5".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
