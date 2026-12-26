      *>--- conformance-case
      *> id: sum_of_a_report_item_reset_on_a_control
      *> rules: [FMT-13.18.54.2, 2002-FMT-13.16.52.1,
      *>    2014-FMT-13.18.54.1, 2014-GR-13.18.54.3-2, GR-13.18.54.4-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.2: the addend may be data-name-1, a numeric item
      *> of the report (D-A, of the detail), and RESET ON may name a
      *> control, data-name-3 (K1, a higher control than the K2 of the
      *> footing).
      *> The footing of K2 shows its sum each time it is presented:
      *>   10                 K2 changed: not reset          SUM  10
      *>   10 + 20            K1 changed: 30, then reset     SUM  30
      *>   5                  the end of the report          SUM   5
      *> §2014:13.18.54.1 and §2002:13.16.52.1 have the same format.
      *> Fails if either form is refused, if the sum is reset at K2, or
      *> if it is not reset at K1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMRSET.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SUMRSET.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  K1   PIC 9 VALUE 1.
       01  K2   PIC 9 VALUE 1.
       01  W-A  PIC 99 VALUE 10.
       01  W-E  PIC ZZ9.
       REPORT SECTION.
       RD  R CONTROLS ARE K1 K2.
       01  D TYPE DETAIL LINE PLUS 1.
           03  D-A COLUMN 1 PIC 99 SOURCE W-A.
       01  F-2 TYPE CONTROL FOOTING K2 LINE PLUS 1.
           03  T-2 COLUMN 1 PIC 999 SUM OF D-A RESET ON K1.
       01  F-1 TYPE CONTROL FOOTING K1 LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "M".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-S SECTION.
           USE BEFORE REPORTING F-2.
       F-P.
           MOVE T-2 TO W-E.
           DISPLAY "SUM " W-E.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D.
           MOVE 2 TO K2. MOVE 20 TO W-A.
           GENERATE D.
           MOVE 2 TO K1. MOVE 5 TO W-A.
           GENERATE D.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
