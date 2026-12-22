      *>--- conformance-case
      *> id: sum_clause_standard_decimal
      *> rules: [GR-11.9.5.2-3, 2014-GR-11.9.4.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2023 11.9.5.2 GR3 (2014 11.9.4.2 GR4): with STANDARD-DECIMAL
      *> the SUM clause uses standard-decimal arithmetic. 2 / 7 has
      *> 34 digits; times 7 it is 1.999... of 35 digits, which rounds
      *> to 2 in the 34-digit intermediate. A technique that
      *> truncates (WiseOwl COBOL's NATIVE,
      *> sum_clause_native_technique) stores 1.999999999999999999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SD18SUM.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "sd18sum.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC 9 VALUE 2.
       01  WS-E    PIC 9.9(18).
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  CF-F TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  CTR COLUMN 1 PIC 9V9(18) SUM WS-A / 7 * 7.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           MOVE CTR TO WS-E.
           DISPLAY "SUM " WS-E.
           TERMINATE R-1.
           CLOSE PRT.
           STOP RUN.
