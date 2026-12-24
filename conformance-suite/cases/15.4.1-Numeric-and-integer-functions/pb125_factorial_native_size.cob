*>--- conformance-case
*> id: pb125_factorial_native_size
*> rules: [RV-15.36.4-1, RV-15.4.1-p5, DOC-A.1-123, DOC-A.1-179]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB125, PB8140 - FACTORIAL under native arithmetic. §2023:15.36.3 AR1 admits every
      *> nonnegative integer and §2023:15.36.4 RV1 gives n * (n - 1)! with no limit; native arithmetic forms
      *> integers exactly (DOC-A.1-123) up to 10 ** 6145 in magnitude, past which a value is the size error condition
      *> (DOC-A.1-179; §2023:14.7.5). Expected values: arbitrary-precision integers.
      *>   A  33! / 31! = 33 * 32, 33! the largest factorial of 38 digits or fewer that a 128-bit integer holds
      *>   B  34! / 32! = 34 * 33        C  34!, its high-order 31 digits of 39
      *>   D  50! by a data item, 65 digits, MOD 1000000007
      *>   E  MOVE of 34!: its low-order 31 digits
      *>   F  34! > 33! and 34! = 33! * 34
      *>   G  3 ** 3!, the function's value as an exponent, times 3 ** 24: 3 ** 30 exactly
      *>   H  2200! has 6400 digits: a size error, taken by the phrase, R unchanged
      *> A 128-bit carrier ends the run at B or gives a cut value; a binary64 power gives G in 17 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB125FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(31).
       01 N PIC 9(4) VALUE 50.
       01 K PIC 9(4) VALUE 3.
       01 R-E PIC Z(30)9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FACTORIAL(33) / FUNCTION FACTORIAL(31)
           MOVE R TO R-E
           DISPLAY "A " R-E
           COMPUTE R = FUNCTION FACTORIAL(34) / FUNCTION FACTORIAL(32)
           MOVE R TO R-E
           DISPLAY "B " R-E
           COMPUTE R = FUNCTION FACTORIAL(34) / 10 ** 8
           MOVE R TO R-E
           DISPLAY "C " R-E
           COMPUTE R = FUNCTION MOD(FUNCTION FACTORIAL(N) 1000000007)
           MOVE R TO R-E
           DISPLAY "D " R-E
           MOVE FUNCTION FACTORIAL(34) TO R
           MOVE R TO R-E
           DISPLAY "E " R-E
           IF FUNCTION FACTORIAL(34) > FUNCTION FACTORIAL(33)
               AND FUNCTION FACTORIAL(34) = FUNCTION FACTORIAL(33) * 34
               DISPLAY "F TRUE" ELSE DISPLAY "F FALSE" END-IF
           COMPUTE R = 3 ** (FUNCTION FACTORIAL(K) + 24)
           MOVE R TO R-E
           DISPLAY "G " R-E
           MOVE 2200 TO N
           COMPUTE R = FUNCTION FACTORIAL(N) / FUNCTION FACTORIAL(N)
               ON SIZE ERROR
               MOVE R TO R-E
               DISPLAY "H SIZE ERROR " R-E
               NOT ON SIZE ERROR
               MOVE R TO R-E
               DISPLAY "H STORED " R-E
           END-COMPUTE
           STOP RUN.
