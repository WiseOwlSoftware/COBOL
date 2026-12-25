      *>--- conformance-case
      *> id: pb7713_standard_report_transfers_2002
      *> rules: [2002-GR-11.8.4.2-2, 2002-GR-13.16.52.3-3,
      *>     2002-GR-13.16.51.3-2, 2002-GR-8.8.1.3.1.3-3,
      *>    2002-GR-8.8.1.3-p1, 2002-GR-13.16.52.3-1,
      *>    2002-GR-8.8.1.3.1.3-p1]
      *> accept: [2002]
      *> requires: [A.1-159]
      *> source-format: fixed
      *> output-file: {name: PB7713R2.TXT,
      *>    expected: pb7713_standard_report_transfers_2002.exp}
      *>---
      *> Under ARITHMETIC IS STANDARD the techniques used in handling
      *> "the SUM clause" are standard arithmetic's (§2002:11.8.4.2 GR2,
      *> §2014:11.9.4.2 GR2), and a standard intermediate data item
      *> moved to a resultant "for which the ROUNDED phrase has not been
      *> specified" is rounded to 31 digits, half away from zero
      *> (§2002:8.8.1.3.1.3 situation 3, §2014:8.8.1.3.1.3.1).
      *> B + C = 1.0000000000000000000000000000005 has 32 digits, so
      *> 31 digits are 1.000000000000000000000000000001.
      *> ADD: the ADD statement the addition is consistent with
      *>   (§2002:13.16.52.3 GR3), into PIC 9V9(30).
      *> SUM: the sum counter of SUM B C, same description. A counter
      *>   that skips the rounding holds 1.
      *> The report file: SOURCE B + C is an implicit COMPUTE without
      *>   the ROUNDED phrase (§2002:13.16.51.3 GR2), rounded to 31
      *>   digits; SOURCE B + C ROUNDED rounds the 32 digits to the
      *>   item's 30 decimals, the same value; and the counter's
      *>   footing.
      *> EDT: COMPUTE into a floating-point numeric-edited item, whose
      *>   three digits are cut after the 31-digit rounding:
      *>   1.9999999999999999999999999999995 is 2 in 31 digits.
      *> EDR: the same with ROUNDED, where the item's own digit count
      *>   rounds the 32 digits, 2.00 too; EDN: 30 nines and a 4 round
      *>   to 30 nines, which the item cuts to 1.99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7713R2.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7713R2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  B PIC 9V9(30) VALUE 1.
       01  C PIC V9(31) VALUE .0000000000000000000000000000005.
       01  D PIC 9V9(30) VALUE 1.999999999999999999999999999999.
       01  C4 PIC V9(31) VALUE .0000000000000000000000000000004.
       01  W PIC 9V9(30).
       01  W-X REDEFINES W PIC X(31).
       01  E PIC +9.99E+9.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9.9(30) SOURCE IS B + C.
           03  COLUMN 35 PIC 9.9(30) SOURCE IS B + C ROUNDED.
       01  CF-F TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  CTR COLUMN 1 PIC 9V9(30) SUM B C.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD B C GIVING W
           DISPLAY "ADD " W-X
           OPEN OUTPUT PRT
           INITIATE R-1
           GENERATE DE-1
           MOVE CTR TO W
           DISPLAY "SUM " W-X
           TERMINATE R-1
           CLOSE PRT
           COMPUTE E = D + C
           DISPLAY "EDT " E
           COMPUTE E ROUNDED = D + C
           DISPLAY "EDR " E
           COMPUTE E = D + C4
           DISPLAY "EDN " E
           STOP RUN.
