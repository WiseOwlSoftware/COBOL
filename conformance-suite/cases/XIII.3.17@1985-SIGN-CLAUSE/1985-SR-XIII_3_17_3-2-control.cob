      *>--- conformance-case
      *> id: 1985-SR-XIII_3_17_3-2-control
      *> rules: [1985-SR-XIII.3.17.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.17.3 SR2: "The numeric data description entries
      *> to which the SIGN clause applies must be described, implicitly
      *> or explicitly, as USAGE IS DISPLAY." The program without the
      *> violation; the control of 1985-SR-XIII_3_17_3-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RUC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RUC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC S9(3) DISPLAY
               SIGN IS LEADING SEPARATE CHARACTER SOURCE W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
