      *>--- conformance-case
      *> id: report-value-negative-for-an-unsigned-item-85
      *> rules: [1985-SR-XIII.3.22.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: report-value-negative-for-an-unsigned-item-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.22.3 SR2: "A numeric literal in a VALUE clause
      *> of an item must have a value which is within the range of
      *> values indicated by the PICTURE clause". The values of PIC 99
      *> begin at 0, and the literal is -12. No program breaks the
      *> lower bound of an unsigned item alone: a signed literal needs
      *> a signed PICTURE too (SR1). The item in column 5 has the same
      *> literal and an S. Fails if only the number of the integer
      *> digits is compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203VNUF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "m12rw.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         05  COLUMN 1 PIC 99 VALUE -12.
           05  COLUMN 5 PIC S99 SIGN LEADING SEPARATE VALUE -12.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
