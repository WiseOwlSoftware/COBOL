      *>--- conformance-case
      *> id: pb8255_exact_power_into_floating_resultant
      *> rules: [GR-8.8.1.3-p1, DOC-A.1-123, DOC-A.1-179, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8255. DOC-A.1-123: an expression whose resultants
      *> are all floating-point is evaluated in binary64, one operator
      *> at a time, except that a fixed-point value raised to an
      *> integer exponent is the exact power, whatever the resultant.
      *> The power alone is rounded once into the resultant, toward
      *> zero; beside another operator it enters as the nearest
      *> binary64.
      *> X is 2 to the power 53 plus 1, which no binary64 holds. Its
      *> exact square is 2 to the power 106 plus 2 to the power 54 plus
      *> 1, and the binary64 product of X by X is 2 to the power 106:
      *> the two lines POWER and PRODUCT differ by one binary64, and
      *> OPERAND is their difference, 2 to the power 54.
      *> An exact power past the binary64 range is the finite value
      *> farthest from zero (DOC-A.1-70), and one of 10 to the power
      *> 6145 or more has no intermediate (DOC-A.1-179): the size error
      *> condition.
      *> The last line is the control: a floating-point base takes the
      *> binary64 power.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8255.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(16) VALUE 9007199254740993.
       01 Y FLOAT-LONG.
       01 R FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE X TO Y.
           COMPUTE R = X ** 2.
           DISPLAY "POWER    " R.
           COMPUTE R = X * X.
           DISPLAY "PRODUCT  " R.
           MULTIPLY X BY X GIVING R.
           DISPLAY "MULTIPLY " R.
           COMPUTE R = X / 1.
           DISPLAY "QUOTIENT " R.
           DIVIDE X BY 1 GIVING R.
           DISPLAY "DIVIDE   " R.
           COMPUTE R = 1 - 0.9.
           DISPLAY "DIFFER   " R.
           COMPUTE R = X ** 2 - X * X.
           DISPLAY "OPERAND  " R.
           COMPUTE R = X ** -1.
           DISPLAY "RECIPROC " R.
           COMPUTE R = X ** 20.
           DISPLAY "PAST     " R.
           MOVE 5 TO R.
           COMPUTE R = X ** 400
             ON SIZE ERROR DISPLAY "RANGE    SIZE ERROR " R
             NOT ON SIZE ERROR DISPLAY "RANGE    STORED " R.
           COMPUTE R = Y ** 2.
           DISPLAY "FLOATING " R.
           STOP RUN.
