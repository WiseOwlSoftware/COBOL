      *>--- conformance-case
      *> id: pb1245-group-indicate-no-column
      *> rules: [SR-13.18.28.3-1, 2014-SR-13.18.28.2-1,
      *>    2002-SR-13.16.26.2-1, 1985-SR-XIII.3.13.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1245-group-indicate-no-column-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * §2023:13.18.28.3 SR1: "The GROUP INDICATE clause may be specified
      * only within a detail report group description, in an elementary
      * entry that also contains a COLUMN clause and a SOURCE or VALUE
      * clause." (§2002:13.16.26.2 SR1 and §2014:13.18.28.2 SR1 say the
      * same.)
      * This leg: the entry has no COLUMN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1245NC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB1245NC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WA PIC X(5) VALUE "AAAAA".
       01  WB PIC X(5) VALUE "BBBBB".
       REPORT SECTION.
       RD  R.
       01  DA TYPE DETAIL LINE PLUS 1.
<<         03 WX PIC X(5) SOURCE WA GROUP INDICATE.
           03 COLUMN 10 PIC X(5) SOURCE WB.
       PROCEDURE DIVISION.
       MAIN-P0.
           OPEN OUTPUT RPT-FILE. INITIATE R.
           GENERATE DA.
           TERMINATE R. CLOSE RPT-FILE. STOP RUN.
