*>--- conformance-case
*> id: numeric_arguments_of_functions_since_2002
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6,
*>    AR-15.7.3-1, 2014-AR-15.7.2-1, 2002-AR-15.6.2-1, AR-15.34.3-1,
*>    2014-AR-15.31.2-1, 2002-AR-15.29.2-1, AR-15.35.3-1,
*>    2014-AR-15.32.2-1, 2002-AR-15.30.2-1, AR-15.81.3-1,
*>    2014-AR-15.76.2-1, 2002-AR-15.66.2-1, AR-15.88.3-1,
*>    2014-AR-15.81.2-1, 2002-AR-15.71.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of abs-alphanumeric-argument and the other tests that name
*> it: each function has an argument of the number, class, category and
*> type that its definition asks for (§2023:8.4.3.2.3 SR8). The flagged
*> tests replace the argument in one statement each.
IDENTIFICATION DIVISION.
PROGRAM-ID. NUMERICA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N1 PIC 9 VALUE 1.
01 X1 PIC X VALUE "1".
01 E PIC 99.99.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E ROUNDED = FUNCTION ABS (N1)
    DISPLAY "ABS   " E
    COMPUTE E ROUNDED = FUNCTION EXP (N1)
    DISPLAY "EXP   " E
    COMPUTE E ROUNDED = FUNCTION EXP10 (N1)
    DISPLAY "EXP10 " E
    COMPUTE E ROUNDED = FUNCTION SIGN (N1)
    DISPLAY "SIGN  " E
    COMPUTE E ROUNDED = FUNCTION SUM (N1 3)
    DISPLAY "SUM   " E
    STOP RUN.
