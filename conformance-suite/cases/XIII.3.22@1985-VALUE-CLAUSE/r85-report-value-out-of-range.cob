      *>--- conformance-case
      *> id: r85-report-value-out-of-range
      *> rules: [1985-SR-XIII.3.22.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-report-value-out-of-range-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.22.3 SR2: "A numeric literal in a VALUE clause of
      *> an item must have a value which is within the range of values
      *> indicated by the PICTURE clause, and must not have a value
      *> which would require truncation of nonzero digits." The value
      *> 123 is not in the range of PIC 99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85R1F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85R1F.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         05  COLUMN 1 PIC 99 VALUE 123.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
