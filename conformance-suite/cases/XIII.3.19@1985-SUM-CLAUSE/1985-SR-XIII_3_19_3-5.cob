      *>--- conformance-case
      *> id: 1985-SR-XIII_3_19_3-5
      *> rules: [1985-SR-XIII.3.19.3-5, 1985-SR-XIII.3.5.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIII_3_19_3-5-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.19.3 SR5: "The highest permissible qualifier of a
      *> sum counter is the report-name." The report file qualifies the
      *> sum counter TOT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RKF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RKF.RPT".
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
           05  TOT COLUMN 1 PIC 9(5) SUM W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
<<         MOVE TOT OF RPT OF PRT TO W-N.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
