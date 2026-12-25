*>--- conformance-case
*> id: power_with_a_negative_exponent_standard
*> rules: [2002-GR-8.8.1.3.6-3, 2014-GR-8.8.1.3.6-3]
*> accept: [2002, 2014]
*> requires: [arithmetic-standard-2002]
*> source-format: free
*>---
*> §2002:8.8.1.3.6 GR3 (§2014:8.8.1.3.6 GR3): with an exponent less than zero the result is that of
*> "(1 / (operand-1 ** FUNCTION ABS (operand-2)))".
*> 3 ** -3 is 1 / 27, whose decimal digits repeat 037. The intermediate results have 32 digits, and N keeps
*> the first 29 decimals of the quotient (no ROUNDED phrase): nine times 037, then 03. A power computed in binary
*> floating-point agrees in about 17 digits only.
*> (-2) ** -3 is 1 / ((-2) ** 3), 1 / -8: negative. A compiler that takes the power of the absolute value gives 0.125.
IDENTIFICATION DIVISION.
PROGRAM-ID. PWRNEGS.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC S9 VALUE 3.
01 E PIC S9 VALUE -3.
01 N PIC S9V9(29).
01 N-E PIC -9.9(29).
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE N = B ** E
    MOVE N TO N-E
    DISPLAY "[" N-E "]"
    MOVE -2 TO B
    COMPUTE N = B ** E
    MOVE N TO N-E
    DISPLAY "[" N-E "]"
    STOP RUN.
