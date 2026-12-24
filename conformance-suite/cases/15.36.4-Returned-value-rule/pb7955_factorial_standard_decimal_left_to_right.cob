      *>--- conformance-case
      *> id: pb7955_factorial_standard_decimal_left_to_right
      *> rules: [RV-15.36.4-1, RV-15.4.1-1, 2014-RV-15.33.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> kb/Work PB7955. FACTORIAL (n) is n * (n - 1) * ... * 1
      *> (15.36.4 RV1c), and under standard-decimal arithmetic "the
      *> returned value shall equal the value of the equivalent
      *> arithmetic expression" (15.4.1 RV1), evaluated "from left to
      *> right" (2023 8.8.1.2 GR3; 2014 8.8.1.1 GR3) with each product
      *> rounded to 34 digits. 37! fits in 34 digits; from 38 on the
      *> direction shows:
      *>   38 * 37 * ... * 1  5.230226174666011117600072241000746E+44
      *>   1 * 2 * ... * 38   5.230226174666011117600072241000742E+44
      *> LINE 1: the function against its expression written out.
      *> LINE 2: the last three digits, (F(38) less
      *>   5.230226174666011117600072241E+44) / 10 ** 11.
      *> LINE 3: 40, whose expression ends in 164 (the other order
      *>   gives 156): 8.159152832478977343456112695961164E+47.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7955FA.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 38.
       01  R PIC 9(6).
       01  RX REDEFINES R PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION FACTORIAL (N) =
             38 * 37 * 36 * 35 * 34 * 33 * 32 * 31 * 30 * 29 *
             28 * 27 * 26 * 25 * 24 * 23 * 22 * 21 * 20 * 19 *
             18 * 17 * 16 * 15 * 14 * 13 * 12 * 11 * 10 * 9 * 8
             * 7 * 6 * 5 * 4 * 3 * 2 * 1
             DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL".
           COMPUTE R = (FUNCTION FACTORIAL (N)
             - 5.230226174666011117600072241E+44) / (10 ** 11).
           DISPLAY RX.
           MOVE 40 TO N.
           COMPUTE R = (FUNCTION FACTORIAL (N)
             - 8.159152832478977343456112695961E+47) / (10 ** 14).
           DISPLAY RX.
           STOP RUN.
