      *>--- conformance-case
      *> id: r85-report-value-truncated-control
      *> rules: [1985-SR-XIII.3.22.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.22.3 SR2: "A numeric literal in a VALUE clause of
      *> an item must have a value which is within the range of values
      *> indicated by the PICTURE clause, and must not have a value
      *> which would require truncation of nonzero digits." The program
      *> without the violation; the control of
      *> r85-report-value-truncated. The item of column 5 has a
      *> literal that loses only the digit zero, which the rule allows:
      *> fails if the decimal places of the literal are counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85R2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85R2C.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9V9 VALUE 1.2.
           05  COLUMN 5 PIC 9V9 VALUE 1.20.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
