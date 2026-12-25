      *>--- conformance-case
      *> id: compute_single_operand_standard_arithmetic
      *> rules: [2014-GR-14.9.7.3-1, 2002-GR-14.8.7.3-1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:14.9.7.3 GR1a: "When native arithmetic, standard
      *> arithmetic, or standard-decimal arithmetic is in effect", an
      *> expression of a single fixed-point literal or data item
      *> "evaluates to the exact algebraic value of that literal or
      *> item" (§2002:14.8.7.3 GR1 likewise, "before the application of
      *> any rounding"). Here standard arithmetic is in effect. W and
      *> the literal are 2.25. The value is not rounded or truncated
      *> before it is stored, so ROUNDED gives 2.3 and without it the
      *> store gives 2.2. The larger value has 18 digits: its last digit
      *> is still there, so 5 at the end rounds the digit before it up.
      *> Fails if the value is first cut to the receiver's one decimal
      *> position (2.2 with ROUNDED), or if its last digit is lost.
       PROGRAM-ID. K6CSSA.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V99 VALUE 2.25.
       01 V PIC 9(16)V99 VALUE 1234567890123456.75.
       01 X PIC 9.9.
       01 Y PIC 9(16).9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE X ROUNDED = W
           DISPLAY "ITEM " X
           COMPUTE X = W
           DISPLAY "ITEM " X
           COMPUTE X ROUNDED = 2.25
           DISPLAY "LITERAL " X
           COMPUTE X = 2.25
           DISPLAY "LITERAL " X
           COMPUTE Y ROUNDED = V
           DISPLAY "LONG ITEM " Y
           COMPUTE Y ROUNDED = 1234567890123456.75
           DISPLAY "LONG LITERAL " Y
           STOP RUN.
