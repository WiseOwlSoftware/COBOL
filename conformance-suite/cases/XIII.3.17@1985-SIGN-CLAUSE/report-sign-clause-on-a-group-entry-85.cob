      *>--- conformance-case
      *> id: report-sign-clause-on-a-group-entry-85
      *> rules: [1985-SR-XIII.3.17.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: report-sign-clause-on-a-group-entry-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.17.3 SR1: "The SIGN clause may be specified only
      *> for a numeric data description entry whose PICTURE contains
      *> the character 'S'." The clause stands in the entry of the
      *> report group, a group item, whose subordinate item has the S;
      *> no program breaks this part alone, since the general format
      *> of a group entry has no SIGN clause either. Fails if the rule
      *> of COBOL 2002, which allows a group, is used at 1985.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203SGRF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "m12rw.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT.
<<     01  DET TYPE DETAIL LINE PLUS 1 SIGN LEADING SEPARATE.
           05  COLUMN 1 PIC S9(3) SOURCE W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
