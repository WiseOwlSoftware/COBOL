      *>--- conformance-case
      *> id: value-alphanumeric-literal-national-edited-report-item
      *> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-national-edited-report-item-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR7: "If the item is of category
      *> numeric-edited and the literal is of class alphanumeric or
      *> national, the class of the literal shall conform to that of
      *> the data item". The class of a numeric-edited item of usage
      *> national is national (§2023:8.5.2.1). In 2002 and 2014 the
      *> rule for an item of class national says it: "literals in the
      *> VALUE clause shall be national literals" (§2002:13.16.61.2
      *> SR5, §2014:13.18.63.2 SR5).
      *> The first item, a report item of usage national, has an
      *> alphanumeric literal. A compiler that checks the class in the
      *> data division alone, or for an item of usage display alone,
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VR1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "N1VR1.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         05  COLUMN 1 PIC ZZ9 USAGE NATIONAL VALUE " 10".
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
