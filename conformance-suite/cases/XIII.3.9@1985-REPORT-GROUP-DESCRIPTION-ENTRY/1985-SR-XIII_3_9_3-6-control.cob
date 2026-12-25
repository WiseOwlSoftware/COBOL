      *>--- conformance-case
      *> id: 1985-SR-XIII_3_9_3-6-control
      *> rules: [1985-SR-XIII.3.9.3-6]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR6: "A format 2 entry must contain at least
      *> one optional clause." The program without the violation; the
      *> control of 1985-SR-XIII_3_9_3-6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RMC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RMC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
