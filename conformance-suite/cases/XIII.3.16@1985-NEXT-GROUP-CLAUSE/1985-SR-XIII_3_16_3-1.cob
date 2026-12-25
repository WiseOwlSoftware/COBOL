      *>--- conformance-case
      *> id: 1985-SR-XIII_3_16_3-1
      *> rules: [1985-SR-XIII.3.16.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIII_3_16_3-1-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.16.3 SR1: "A report group entry must not contain
      *> a NEXT GROUP clause unless the description of that report
      *> group contains at least one LINE NUMBER clause." The control
      *> footing has a NEXT GROUP clause and no LINE NUMBER clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RTF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RTF.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
<<     01  TYPE CONTROL FOOTING FINAL NEXT GROUP PLUS 1.
           05  TOT PIC 9(5) SUM W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
