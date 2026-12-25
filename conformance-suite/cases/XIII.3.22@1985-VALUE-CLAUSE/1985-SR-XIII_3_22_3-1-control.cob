      *>--- conformance-case
      *> id: 1985-SR-XIII_3_22_3-1-control
      *> rules: [1985-SR-XIII.3.22.3-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.22.3 SR1: "A signed numeric literal must have
      *> associated with it a signed numeric PICTURE character-string."
      *> The program without the violation; the control of
      *> 1985-SR-XIII_3_22_3-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RYC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RYC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
