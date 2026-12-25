*>--- conformance-case
*> id: sum-alphanumeric-later-argument
*> rules: [AR-15.88.3-1, 2014-AR-15.81.2-1, 2002-AR-15.71.2-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: numeric_arguments_of_functions_since_2002
*> source-format: free
*>---
*> §2023:15.88.3 AR1: "Argument-1 shall be of class numeric."
*> The format of SUM repeats argument-1, so
*> the rule holds for each argument that is written. The first is
*> numeric and the second, X1, is of class alphanumeric, although
*> it holds a digit. A compiler that looks at the first argument
*> alone accepts it.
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
    COMPUTE E ROUNDED = FUNCTION SUM (3 X1) *> <<
    DISPLAY "SUM   " E
    STOP RUN.
