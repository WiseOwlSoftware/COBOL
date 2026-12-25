      *>--- conformance-case
      *> id: 1985-SR-XIII_3_19_3-3
      *> rules: [1985-SR-XIII.3.19.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIII_3_19_3-3-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.19.3 SR3: "A SUM clause can appear only in the
      *> description of a control footing report group." The SUM clause
      *> stands in a detail group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RWF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RWF.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-N.
<<         05  COLUMN 9 PIC 9(5) SUM W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
