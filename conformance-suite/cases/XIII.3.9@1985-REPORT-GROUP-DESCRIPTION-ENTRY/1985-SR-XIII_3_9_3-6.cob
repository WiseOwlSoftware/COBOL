      *>--- conformance-case
      *> id: 1985-SR-XIII_3_9_3-6
      *> rules: [1985-SR-XIII.3.9.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIII_3_9_3-6-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR6: "A format 2 entry must contain at least
      *> one optional clause." The entry of level 05 has no clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RMF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RMF.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL.
<<         05.
               10  LINE PLUS 1 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
