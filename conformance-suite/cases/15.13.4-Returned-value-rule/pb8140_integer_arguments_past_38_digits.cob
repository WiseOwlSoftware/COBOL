      *>--- conformance-case
      *> id: pb8140_integer_arguments_past_38_digits
      *> rules: [RV-15.13.4-1, RV-15.75.4-2, DOC-A.1-145]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8140 - an integer argument whose rules set no upper
      *> limit takes a value of any size.
      *>   A  BOOLEAN-OF-INTEGER of 10 ** 40, "any positive integer"
      *>      (§2023:15.13.3 AR1): its 140 low-order bits
      *>      (§2023:15.13.4 RV1).
      *>   B  the same of (10 ** 18 - 1) cubed, a product of 54 digits.
      *>   C  its 8 low-order bits alone, 255: a value longer than the
      *>      result is truncated on the left.
      *>   D  RANDOM of 10 ** 40, "zero or a positive integer"
      *>      (§2023:15.75.3 AR2): the same seed gives the same first
      *>      value (§2023:15.75.4 RV2), which is at least 0 and less
      *>      than 1 (§2023:15.75.4 RV1).
      *> A 128-bit integer intake ends the run at A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8140A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9(18) VALUE 999999999999999999.
       01 B PIC 1(140).
       01 C PIC 1(8).
       01 P PIC X(140).
       01 X PIC 9V9(9).
       01 Y PIC 9V9(9).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (10 ** 40, 140) TO B.
           MOVE B TO P.
           DISPLAY "A " P (1:50).
           DISPLAY "  " P (51:50).
           DISPLAY "  " P (101:40).
           MOVE FUNCTION BOOLEAN-OF-INTEGER (T * T * T, 140) TO B.
           MOVE B TO P.
           DISPLAY "B " P (1:50).
           DISPLAY "  " P (51:50).
           DISPLAY "  " P (101:40).
           MOVE FUNCTION BOOLEAN-OF-INTEGER (T * T * T, 8) TO C.
           MOVE C TO P.
           DISPLAY "C " P.
           COMPUTE X = FUNCTION RANDOM (10 ** 40).
           COMPUTE Y = FUNCTION RANDOM (3).
           COMPUTE Y = FUNCTION RANDOM (10 ** 40).
           IF X = Y AND X < 1
               DISPLAY "D SAME"
           ELSE
               DISPLAY "D DIFFERENT"
           END-IF.
           STOP RUN.
