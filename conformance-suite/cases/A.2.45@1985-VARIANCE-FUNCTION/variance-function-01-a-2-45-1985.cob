      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f39_05
      *> rules: [1989-AR-A.2.45.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.45.3 AR1 - "Argument-1 must be class numeric": the
      *> argument-1 series mixes an integer literal, an unsigned
      *> integer item, a signed item, a decimal item, a decimal
      *> literal and an arithmetic expression, each class numeric, and
      *> the program must be accepted. The series is 2 4 4 4 5 5 7 9;
      *> §1989:A.2.45.4 RV2 defines the variance as the square of the
      *> standard deviation of A.2.41.4 RV2: mean 5, squared
      *> differences summing to 32, 32 / 8 = 4, so VAR=4.00 (ROUNDED,
      *> since RV1 makes the value an approximation). A leg fails on a
      *> refused numeric argument or a series value read wrongly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3905.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U4              PIC 9 VALUE 4.
       01  S4              PIC S9 VALUE +4.
       01  D5              PIC 9V9 VALUE 5.0.
       01  E3              PIC 9 VALUE 3.
       01  R               PIC 9.99.
       01  W               PIC 9V99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W ROUNDED = FUNCTION VARIANCE
               (2 U4 S4 4 D5 5.0 E3 + 4 9).
           MOVE W TO R.
           DISPLAY "VAR=" R.
           EXIT PROGRAM.
       END PROGRAM G85F3905.
      *>--- test
      *> id: g85_f37_09
      *> rules: [1989-FMT-A.2.45.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.45.2 - FUNCTION VARIANCE ( { argument-1 } ... ): one
      *> argument, two, and eight (items and literals mixed) must each
      *> be accepted. Values per §1989:A.2.45.4 RV2 (the square of the
      *> standard deviation, §1989:A.2.41.4 RV2) and RV3, rounded to
      *> four places: (2 4 4 4 5 5 7 9) -> 32 / 8 = 4; (3) one value ->
      *> 0; (1 3) -> 2 / 2 = 1; (N2=-1.25 N1=7) mean 2.875, deviations
      *> +-4.125, squares 17.015625 each, / 2 = 17.015625 -> 17.0156.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3709.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1      PIC 9(3)    VALUE 7.
       01 N2      PIC S9V99   VALUE -1.25.
       01 D2      PIC 9       VALUE 2.
       01 R       PIC S9(3)V9(4).
       01 E       PIC -ZZ9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R ROUNDED = FUNCTION VARIANCE (D2 4 4 4 5 5 7 9).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R ROUNDED = FUNCTION VARIANCE (3).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R ROUNDED = FUNCTION VARIANCE (1 3).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R ROUNDED = FUNCTION VARIANCE (N2 N1).
           MOVE R TO E. DISPLAY "[" E "]".
           EXIT PROGRAM.
       END PROGRAM G85F3709.
      *>--- test
      *> id: 1989-RV-A_2_45_1-p1
      *> rules: [1989-RV-A.2.45.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.45.1 p1 (THE VARIANCE FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21VAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION VARIANCE(2 4 4 4 5 5 7 9).
           IF NOT (R = 4)
               DISPLAY "BAD VAR1" MOVE 1 TO E.
           COMPUTE R = FUNCTION VARIANCE(1 2).
           IF NOT (R = 0.25)
               DISPLAY "BAD VAR2" MOVE 1 TO E.
           COMPUTE W = FUNCTION VARIANCE(1 3) + 0.
           IF E = 0 DISPLAY "S21VAR OK" ELSE DISPLAY "S21VAR FAIL".
           EXIT PROGRAM.
       END PROGRAM S21VAR.
