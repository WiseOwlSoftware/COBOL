*>--- conformance-case
*> id: subtract_standard_arithmetic_sum_then_difference
*> rules: [2002-GR-14.8.40.3-1, 2014-GR-14.9.40.3-1, 2002-GR-14.8.40.3-2, 2014-GR-14.9.40.3-2]
*> accept: [2002, 2014]
*> requires: [arithmetic-standard-2002]
*> source-format: free
*>---
*> §2002:14.8.40.3 GR1 (§2014:14.9.40.3 GR1): when standard arithmetic is in effect the initial evaluation is the sum
*> of the operands before FROM "in the order in which they are specified", and the result of the subtraction that of
*> the expression identifier-2 less the initial evaluation; GR2, for the GIVING phrase, has operand-2 less that sum in
*> parentheses. An addition gives "the exact sum truncated to 32 significant digits" (§2002:8.8.1.3.2).
*> X is 10 ** 30, Z .04 and Y -(10 ** 30). X + Z needs 33 digits and is truncated to X; adding Y gives 0, and .08 less
*> 0 is .08. A compiler that takes the operands from .08 one after the other loses no digit and stores .04.
*> K is 10 ** 30. K - .001 has 33 digits, thirty nines before the point and three after it; truncated to 32 digits it
*> ends in .99, and it is rounded to 31 digits when it is moved to K (§2002:8.8.1.3.1.3), which gives 10 ** 30
*> again. A compiler that forms only the sum in standard arithmetic, and subtracts it exactly, stores thirty nines.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBSTDSD.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9(31) VALUE 1000000000000000000000000000000.
01 Y PIC S9(31) VALUE -1000000000000000000000000000000.
01 Z PIC V99 VALUE .04.
01 R PIC 9V99 VALUE .08.
01 W PIC 9V99 VALUE .08.
01 G PIC 9V99 VALUE 9.
01 K PIC 9(31) VALUE 1000000000000000000000000000000.
01 E PIC 9.99.
PROCEDURE DIVISION.
MAIN-P.
    SUBTRACT X Z Y FROM R
    MOVE R TO E
    DISPLAY "FROM   " E
    SUBTRACT X Z Y FROM W GIVING G
    MOVE G TO E
    DISPLAY "GIVING " E
    SUBTRACT .001 FROM K
    IF K = X
        DISPLAY "LAST SUBTRACTION IN 32 DIGITS"
    ELSE
        DISPLAY "LAST SUBTRACTION EXACT"
    END-IF
    STOP RUN.
