      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f39_04
      *> rules: [1989-AR-A.2.41.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.41.3 AR1 - "Argument-1 must be class numeric": the
      *> argument-1 series mixes an integer literal, an unsigned
      *> integer item, a signed item, a decimal item, a decimal
      *> literal and an arithmetic expression, each class numeric, and
      *> the program must be accepted. The series is 2 4 4 4 5 5 7 9;
      *> by §1989:A.2.41.4 RV2 its mean is 40 / 8 = 5, the squared
      *> differences 9 1 1 1 0 0 4 16 sum to 32, 32 / 8 = 4 and the
      *> square root is 2, so SD=2.00 (ROUNDED, since RV1 makes the
      *> value an approximation). A leg fails on a refused numeric
      *> argument or a series value read wrongly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3904.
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
           COMPUTE W ROUNDED = FUNCTION STANDARD-DEVIATION
               (2 U4 S4 4 D5 5.0 E3 + 4 9).
           MOVE W TO R.
           DISPLAY "SD=" R.
           EXIT PROGRAM.
       END PROGRAM G85F3904.
      *>--- test
      *> id: g85_f37_08
      *> rules: [1989-FMT-A.2.41.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.41.2 - FUNCTION STANDARD-DEVIATION ( { argument-1 }
      *> ... ): one argument, two, and eight (items and literals mixed)
      *> must each be accepted. Values per §1989:A.2.41.4 RV2 and RV3,
      *> rounded to four places since the value is an approximation: (2
      *> 4 4 4 5 5 7 9) mean 5, squares 9 1 1 1 0 0 4 16 = 32, / 8 = 4,
      *> root 2; (5) one value -> 0; (1 3) mean 2, squares 1 1, / 2 = 1,
      *> root 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3708.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N2      PIC 9       VALUE 2.
       01 N9      PIC 9       VALUE 9.
       01 R       PIC S9(3)V9(4).
       01 E       PIC -ZZ9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R ROUNDED = FUNCTION STANDARD-DEVIATION
               (N2 4 4 4 5 5 7 N9).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R ROUNDED = FUNCTION STANDARD-DEVIATION (5).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R ROUNDED = FUNCTION STANDARD-DEVIATION (1 3).
           MOVE R TO E. DISPLAY "[" E "]".
           EXIT PROGRAM.
       END PROGRAM G85F3708.
      *>--- test
      *> id: 1989-RV-A_2_41_1-p1
      *> rules: [1989-RV-A.2.41.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.41.1 p1 (THE STANDARD-DEVIATION FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21SDEV.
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
           COMPUTE R =
               FUNCTION STANDARD-DEVIATION(2 4 4 4 5 5 7 9).
           IF NOT (R = 2)
               DISPLAY "BAD SD1" MOVE 1 TO E.
           COMPUTE R = FUNCTION STANDARD-DEVIATION(1 2).
           IF NOT (R = 0.5)
               DISPLAY "BAD SD2" MOVE 1 TO E.
           COMPUTE W = FUNCTION STANDARD-DEVIATION(1 3) + 0.
           IF E = 0 DISPLAY "S21SDEV OK" ELSE DISPLAY "S21SDEV FAIL".
           EXIT PROGRAM.
       END PROGRAM S21SDEV.
      *>--- test
      *> id: 1989-RV-A_2_41_4-3
      *> rules: [1989-RV-A.2.41.4-3]
      *> accept: [85]
      *>---
      *> §1989:A.2.41.4 RV3 (THE STANDARD-DEVIATION FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9(3) VALUE 42.
       01 WS-R PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-R = FUNCTION STANDARD-DEVIATION (WS-X).
           DISPLAY WS-R.
           EXIT PROGRAM.
       END PROGRAM SDTEST.
