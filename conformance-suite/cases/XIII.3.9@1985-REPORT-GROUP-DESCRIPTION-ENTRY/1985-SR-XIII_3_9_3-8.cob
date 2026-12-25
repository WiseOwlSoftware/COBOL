      *>--- conformance-case
      *> id: 1985-SR-XIII_3_9_3-8
      *> rules: [1985-SR-XIII.3.9.3-8]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIII_3_9_3-8-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR8: "If the USAGE clause appears in a format
      *> 3 entry, that entry must define a printable item." The entry
      *> of TOT has the USAGE clause and no COLUMN clause: it defines
      *> no printable item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ROF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85ROF.RPT".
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
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
<<         05  TOT PIC 9(5) SUM W-N USAGE IS DISPLAY.
           05  COLUMN 1 PIC 9(5) SOURCE TOT.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
