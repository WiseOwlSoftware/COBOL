      *>--- conformance-case
      *> id: 1985-SR-XIII_3_17_3-2
      *> rules: [1985-SR-XIII.3.17.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIII_3_17_3-2-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.17.3 SR2: "The numeric data description entries
      *> to which the SIGN clause applies must be described, implicitly
      *> or explicitly, as USAGE IS DISPLAY." The item with the SIGN
      *> clause is COMPUTATIONAL. Every such item of a report group
      *> also breaks syntax rule 3 of the USAGE clause
      *> (§1985:XIII.3.21.3): no entry breaks this rule alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RUF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RUF.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         05  COLUMN 1 PIC S9(3) COMP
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
