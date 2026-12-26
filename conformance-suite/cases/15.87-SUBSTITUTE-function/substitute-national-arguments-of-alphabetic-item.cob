*>--- conformance-case
*> id: substitute-national-arguments-of-alphabetic-item
*> rules: [AR-15.87.3-2]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: alphabetic_argument_of_trim_and_substitute
*> source-format: free
*>---
*> §2023:15.87.3 AR2: "When argument-1 is an identifier that is class
*> alphabetic or alphanumeric, argument-2 and argument-3 shall be
*> identifiers that are either class alphabetic or class alphanumeric or
*> alphanumeric literals." A3 is alphabetic, and argument-2 and argument-3
*> are national.
*> Fails if the class is checked only when argument-1 is alphanumeric or
*> national.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALPSUBN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A3 PIC A(3) VALUE "ABC".
01 E PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION SUBSTITUTE (A3 N"A" N"Z") TO E *> <<
    DISPLAY "SUBSTITUTE " E
    MOVE FUNCTION TRIM (A3 "A") TO E
    DISPLAY "TRIM " E
    STOP RUN.
