*>--- conformance-case
*> id: trim-numeric-argument-1
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, AR-15.96.3-1,
*>    2014-AR-15.89.2-1]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: data_items_as_argument_1_of_trim
*> source-format: free
*>---
*> Argument-1 of TRIM is of class alphabetic, alphanumeric or national;
*> N3 is of class numeric (§2023:15.96.3 AR1, §2023:8.4.3.2.3 SR8). The
*> control has the same program with an argument that the function takes.
IDENTIFICATION DIVISION.
PROGRAM-ID. DATAITEM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE " A ".
01 N3 PIC 9(3) VALUE 123.
01 E PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TRIM (X3) TO E
    DISPLAY "LITERAL " E
    MOVE FUNCTION TRIM (N3) TO E *> <<
    DISPLAY "NUMERIC " E
    STOP RUN.
