      *>--- conformance-case
      *> id: pb482-sum-addend-not-numeric
      *> rules: [SR-13.18.54.3-5, 2014-SR-13.18.54.2-5,
      *>    2002-SR-13.16.52.2-4, 1985-SR-XIII.3.19.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb482-sum-addend-not-numeric-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * §2023:13.18.54.3 SR5: "If the addend is identifier-1, it shall
      * specify a numeric data item not defined in the report section."
      * (§2002:13.16.52.2 SR4 and §2014:13.18.54.2 SR5 say the same.)
      * WS-TXT is an alphanumeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB482N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb482n1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-TXT PIC X(4) VALUE "1234".
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
       01 CFT TYPE CF FINAL LINE PLUS 1.
<<        02 COLUMN 7 PIC 9999 SUM WS-TXT.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
