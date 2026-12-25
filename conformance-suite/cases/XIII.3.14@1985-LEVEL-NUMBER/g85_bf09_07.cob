      *>--- conformance-case
      *> id: g85_bf09_07
      *> rules: [1985-SR-XIII.3.14.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: g85_bf09_07-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.14.3 SR1: "A level-number is required as the
      *> first element in each data description entry." The entry of
      *> the printable item begins with its COLUMN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RQF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RQF.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
