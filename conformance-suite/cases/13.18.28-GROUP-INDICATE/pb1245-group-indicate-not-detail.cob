      *>--- conformance-case
      *> id: pb1245-group-indicate-not-detail
      *> rules: [SR-13.18.28.3-1, 2014-SR-13.18.28.2-1,
      *>    2002-SR-13.16.26.2-1, 1985-SR-XIII.3.13.3-1,
      *>    1985-SR-XIII.3.9.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1245-group-indicate-not-detail-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.28.3 SR1: "The GROUP INDICATE clause may be specified
      *> only within a detail report group description, in an elementary
      *> entry that also contains a COLUMN clause and a SOURCE or VALUE
      *> clause." (§2002:13.16.26.2 SR1 and §2014:13.18.28.2 SR1 say the
      *> same.)
      *> This leg: the report group is a control heading.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1245ND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB1245ND.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WA PIC X(5) VALUE "AAAAA".
       01  WK PIC X VALUE "1".
       REPORT SECTION.
       RD  R CONTROL IS WK.
       01  HCH TYPE CONTROL HEADING WK LINE PLUS 1.
<<         03 COLUMN 1 PIC X(5) SOURCE WA GROUP INDICATE.
       01  DA TYPE DETAIL LINE PLUS 1.
           03 COLUMN 1 PIC X(5) SOURCE WA.
       PROCEDURE DIVISION.
       MAIN-P0.
           OPEN OUTPUT RPT-FILE. INITIATE R.
           GENERATE DA.
           TERMINATE R. CLOSE RPT-FILE. STOP RUN.
