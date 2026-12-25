      *>--- conformance-case
      *> id: 1985-SR-XIII_3_15_3-9
      *> rules: [1985-SR-XIII.3.15.3-9]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIII_3_15_3-9-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.15.3 SR9: "The first LINE NUMBER clause specified
      *> within a PAGE FOOTING report group must be an absolute LINE
      *> NUMBER clause." The first LINE NUMBER clause of the page
      *> footing is a relative one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RSF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RSF.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 20 LINES HEADING 1
           FIRST DETAIL 2 LAST DETAIL 15 FOOTING 17.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
       01  TYPE PAGE FOOTING.
<<         05  LINE PLUS 1 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
