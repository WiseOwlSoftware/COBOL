      *>--- conformance-case
      *> id: value-national-literal-too-long-for-edited-report-item
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-national-edited-report-item-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR5 (§2002:13.16.61.2 SR5, §2014:13.18.63.2
      *> SR5): "National literals in the VALUE clause of an elementary
      *> item shall not exceed the size indicated by an explicit
      *> PICTURE clause."
      *> The literal has four characters and the numeric-edited item of
      *> usage national three positions. A compiler that measures the
      *> literal of a report item of category national alone, or an
      *> alphanumeric one, accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "N1VR2.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         05  COLUMN 1 PIC ZZ9 USAGE NATIONAL VALUE N" 100".
           05  COLUMN 6 PIC ZZ9 USAGE DISPLAY VALUE " 20".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
