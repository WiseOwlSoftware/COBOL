      *>--- conformance-case
      *> id: pb8090_sum_counter_keeps_every_digit
      *> rules: [GR-13.18.54.4-3, 2014-GR-13.18.54.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.4.11]
      *> source-format: fixed
      *>---
      *> 13.18.54.4 GR3 (2014: 13.18.54.3 GR3): "The adding is
      *> consistent with the general rules of the ADD statement with
      *> the ON SIZE ERROR phrase". 14.9.2.4 GR4 of that statement:
      *> "enough places shall be carried so as not to lose any
      *> significant digits", and FLOAT-BINARY-64 is not one of the
      *> usages it excepts. Each GENERATE adds 10**30 + 1 and the
      *> FLOAT-BINARY-64 value 1 to the counter, which RESET ON FINAL
      *> keeps between the details: 10**30 + 2, then twice that. In
      *> binary64 the first sum is 1000000000000000019884624838656.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8090D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB8090D.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  X PIC 9(31) VALUE 1000000000000000000000000000001.
       01  F USAGE FLOAT-BINARY-64 VALUE 1.
       01  E PIC Z(30)9.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL PAGE LIMIT IS 10 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  TOTAL-S COLUMN 1 PIC Z(30)9 SUM X F RESET ON FINAL.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           MOVE TOTAL-S TO E DISPLAY "ONE   " E
           GENERATE D1
           MOVE TOTAL-S TO E DISPLAY "TWO   " E
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
