      *>--- conformance-case
      *> id: suite23_sum_counter_signed_and_its_addends
      *> rules: [GR-13.18.54.4-1, GR-13.18.54.4-6, GR-13.18.54.4-3,
      *>    2014-GR-13.18.54.3-3, 2014-GR-13.18.54.3-1,
      *>    2014-SR-13.18.54.2-4, SR-13.18.54.3-4,
      *>    2014-GR-13.18.54.3-6, 2002-GR-13.16.52.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR4 c: a data-name-1 of another report group
      *> "either shall not reference a repeating item or shall reference
      *> a repeating item that is subject to at least the same number of
      *> levels": T-7 repeats and its addend D-V does not, so each of the
      *> two occurrences holds the sum of D-V, 8.
      *> §2023:13.18.54.4 GR1: each entry with a SUM clause has a sum
      *> counter of its own, signed even where the PICTURE is not,
      *> with the integral and fractional digits of the PICTURE. T-1,
      *> PIC 99, sums -5 and 8: -5 after the first GENERATE, 3 after
      *> the second (8 or 13 without the sign). T-2 has the same
      *> addend; a USE procedure adds 50 to it, and T-1 keeps 3. T-3,
      *> PIC Z9.99, sums 0.25 and 0.50: two decimals. T-8, PIC Z9.9,
      *> has the same addend and one decimal: 0.2 and then 0.7, as each
      *> addition truncates (0.75 with the decimals of the addend).
      *> GR6: the value added is that of the sum counter for T-6 (C-1,
      *> the sums 1 and 2 of two control groups), of the SOURCE
      *> operand for T-5 (1 and 2), of the VALUE operand for T-4 (4
      *> and 4).
      *> Fails if a counter loses its sign or decimals or is shared,
      *> or an addend of one of the three kinds is not its operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23SUMC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S23SUMC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  K   PIC 9.
       01  W-N PIC S99.
       01  W-S PIC 9.
       01  W-D PIC 9V99.
       01  E   PIC -(3)9.99.
       REPORT SECTION.
       RD  R CONTROLS ARE FINAL K PAGE LIMIT 60 LINES.
       01  D TYPE DETAIL LINE PLUS 1.
           03  D-S COLUMN 1 PIC 9 SOURCE W-S.
           03  D-V COLUMN 3 PIC 9 VALUE 4.
       01  C TYPE CONTROL FOOTING K LINE PLUS 1.
           03  C-1 COLUMN 1 PIC 99 SUM W-S.
       01  F TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           03  T-1 COLUMN 1 PIC 99 SUM W-N.
           03  T-2 COLUMN 5 PIC 99 SUM W-N.
           03  T-3 COLUMN 9 PIC Z9.99 SUM W-D.
           03  T-4 COLUMN 15 PIC 99 SUM D-V.
           03  T-5 COLUMN 19 PIC 99 SUM D-S.
           03  T-6 COLUMN 23 PIC 99 SUM C-1.
           03  T-7 COLUMN 27 PIC 99 OCCURS 2 TIMES STEP 3
                  SUM D-V.
           03  T-8 COLUMN 35 PIC Z9.9 SUM W-D.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-S SECTION.
           USE BEFORE REPORTING F.
       F-P.
           ADD 50 TO T-2.
           MOVE T-1 TO E.
           DISPLAY "SIGNED COUNTER AT THE END " E.
           MOVE T-2 TO E.
           DISPLAY "THE OTHER COUNTER         " E.
           MOVE T-3 TO E.
           DISPLAY "TWO DECIMALS              " E.
           MOVE T-4 TO E.
           DISPLAY "VALUE OPERANDS            " E.
           MOVE T-5 TO E.
           DISPLAY "SOURCE OPERANDS           " E.
           MOVE T-6 TO E.
           DISPLAY "SUM COUNTERS              " E.
           MOVE T-7 (1) TO E.
           DISPLAY "REPEATED, OCCURRENCE 1    " E.
           MOVE T-7 (2) TO E.
           DISPLAY "REPEATED, OCCURRENCE 2    " E.
           MOVE T-8 TO E.
           DISPLAY "ONE DECIMAL               " E.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           MOVE 1 TO K W-S.
           MOVE -5 TO W-N.
           MOVE .25 TO W-D.
           GENERATE D.
           MOVE T-1 TO E.
           DISPLAY "SIGNED COUNTER AFTER ONE  " E.
           MOVE 2 TO K W-S.
           MOVE 8 TO W-N.
           MOVE .5 TO W-D.
           GENERATE D.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
