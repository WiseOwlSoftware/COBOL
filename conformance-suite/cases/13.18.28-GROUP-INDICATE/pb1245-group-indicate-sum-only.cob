*>--- conformance-case
*> id: pb1245-group-indicate-sum-only
*> rules: [SR-13.18.28.3-1, 2014-SR-13.18.28.2-1,
*>    2002-SR-13.16.26.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1245-group-indicate-sum-only-ok
*> requires: [A.4.11]
*> source-format: free
*>---
      *> §2023:13.18.28.3 SR1: "The GROUP INDICATE clause may be specified
      *> only within a detail report group description, in an elementary
      *> entry that also contains a COLUMN clause and a SOURCE or VALUE
      *> clause." (§2002:13.16.26.2 SR1 and §2014:13.18.28.2 SR1 say the
      *> same.)
      *> This leg: the entry has a COLUMN clause and neither a SOURCE nor a
      *> VALUE clause (its value comes from SUM).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1245NS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB1245NS.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WN PIC 9(3) VALUE 1.
       REPORT SECTION.
       RD  R.
       01  DA TYPE DETAIL LINE PLUS 1.
           03 COLUMN 1 PIC ZZ9 SUM WN GROUP INDICATE. *> <<
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE. INITIATE R.
           GENERATE DA.
           TERMINATE R. CLOSE RPT-FILE. STOP RUN.
