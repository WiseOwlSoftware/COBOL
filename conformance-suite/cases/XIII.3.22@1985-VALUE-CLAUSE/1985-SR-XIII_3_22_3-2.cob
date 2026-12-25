      *>--- conformance-case
      *> id: 1985-SR-XIII_3_22_3-2
      *> rules: [1985-SR-XIII.3.22.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIII_3_22_3-2-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.22.3 SR2: "A nonnumeric literal in a VALUE clause
      *> of an item must not exceed the size indicated by the PICTURE
      *> clause." The literal has four characters, and the item has
      *> three.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RZF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RZF.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         05  COLUMN 1 PIC X(3) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
