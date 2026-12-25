      *>--- conformance-case
      *> id: invoke-universal-by-reference-page-counter
      *> rules: [2002-SR-14.8.22.2-9, 2014-SR-14.9.22.2-9,
      *>    SR-14.9.23.3-9]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-universal-by-reference-page-counter-control
      *>---
      *> The leg of §2002:14.8.22.2 SR9, §2014:14.9.22.2 SR9,
      *> §2023:14.9.23.3 SR9: the object reference is universal, so no
      *> formal parameter refuses the item: PAGE-COUNTER is defined in
      *> no section the rule names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IVUPCU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "ivupcu.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 N PIC 9(4) VALUE 1.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(4) SOURCE N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF U NOT = NULL
<<             INVOKE U "M" USING BY REFERENCE PAGE-COUNTER
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
