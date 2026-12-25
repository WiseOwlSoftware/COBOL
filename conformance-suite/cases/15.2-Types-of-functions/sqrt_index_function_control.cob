*>--- conformance-case
*> id: sqrt_index_function_control
*> rules: [GR-15.2-6, 2014-GR-15.2-6, 2002-GR-15.1-6, AR-15.3-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb124-sqrt-index-function: the marked line takes the
*> maximum of two numeric items, a numeric function. The greater is 9, and
*> its square root is 3.
IDENTIFICATION DIVISION.
PROGRAM-ID. SQRTIXC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 IX1 USAGE INDEX.
01 IX2 USAGE INDEX.
01 N1 PIC 9 VALUE 9.
01 N2 PIC 9 VALUE 4.
01 R PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R ROUNDED = FUNCTION SQRT(FUNCTION MAX(N1 N2)) *> <<
    DISPLAY "R=" R
    STOP RUN.
