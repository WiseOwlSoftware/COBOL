*>--- conformance-case
*> id: pb124-sqrt-index-function
*> rules: [GR-15.2-6, 2014-GR-15.2-6, 2002-GR-15.1-6, AR-15.3-10]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: sqrt_index_function_control
*> source-format: free
*>---
*> §2023:15.84.3 AR1 (§2014:15.78.2 AR1, §2002:15.68.2 AR1):
*> "Argument-1 shall be of class numeric." MAX of index data items is an
*> index function, and §2023:15.2 item 6 (§2014:15.2, §2002:15.1) says of
*> those: "These are of the class and category index." SQRT cannot take it.
*> Fails in a compiler that gives MAX of index data items the class numeric
*> (kb/Work PB124).
IDENTIFICATION DIVISION.
PROGRAM-ID. SQRTIXF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 IX1 USAGE INDEX.
01 IX2 USAGE INDEX.
01 N1 PIC 9 VALUE 9.
01 N2 PIC 9 VALUE 4.
01 R PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R ROUNDED = FUNCTION SQRT(FUNCTION MAX(IX1 IX2)) *> <<
    DISPLAY "R=" R
    STOP RUN.
