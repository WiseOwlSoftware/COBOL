      *>--- conformance-case
      *> id: 2014-SR-13_18_28_2-1
      *> rules: [SR-13.18.28.3-1, 2014-SR-13.18.28.2-1,
      *>    2002-SR-13.16.26.2-1, 1985-SR-XIII.3.13.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-13_18_28_2-1-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.28.3 SR1: "The GROUP INDICATE clause may be specified
      *> only within a detail report group description, in an elementary
      *> entry that also contains a COLUMN clause and a SOURCE or VALUE
      *> clause." (§2002:13.16.26.2 SR1 and §2014:13.18.28.2 SR1 say the
      *> same.)
      *> This leg: the entry is not elementary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "d28.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-F REPORT IS R.
       WORKING-STORAGE SECTION.
       01 WA PIC X VALUE "A".
       REPORT SECTION.
       RD R.
       01 DA TYPE DETAIL.
<<        02 LINE PLUS 1 GROUP INDICATE.
             03 COLUMN 1 PIC X SOURCE WA.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "OK"
           STOP RUN.
