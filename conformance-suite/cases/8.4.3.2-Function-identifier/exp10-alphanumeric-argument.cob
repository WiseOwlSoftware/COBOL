*>--- conformance-case
*> id: exp10-alphanumeric-argument
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6,
*>    AR-15.35.3-1, 2014-AR-15.32.2-1, 2002-AR-15.30.2-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: numeric_arguments_of_functions_since_2002
*> source-format: free
*>---
*> An argument of EXP10 is of class numeric; X1 is of class alphanumeric,
*> although it holds a digit (§2023:15.35.3 AR1, §2023:8.4.3.2.3 SR8).
*> The control has the same program with an argument that the function
*> takes.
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
    COMPUTE E ROUNDED = FUNCTION EXP10 (X1) *> <<
    DISPLAY "EXP10 " E
    COMPUTE E ROUNDED = FUNCTION SIGN (N1)
    DISPLAY "SIGN  " E
    COMPUTE E ROUNDED = FUNCTION SUM (N1 3)
    DISPLAY "SUM   " E
    STOP RUN.
