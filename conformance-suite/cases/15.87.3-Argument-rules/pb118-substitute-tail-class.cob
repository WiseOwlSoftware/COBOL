*>--- conformance-case
*> id: pb118-substitute-tail-class
*> rules: [AR-15.87.3-2]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: pb118-substitute-tail-class-control
*> source-format: free
*>---
*> X3 is alphanumeric, so argument-2 and argument-3 "shall be identifiers
*> that are either class alphabetic or class alphanumeric or alphanumeric
*> literals" (§2023:15.87.3 AR2), and the format repeats the pair
*> (§2023:15.87.2). The first pair of the marked line is alphanumeric and
*> the second one national (kb/Work PB118). A compiler that checks the
*> class of the first pair only accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB118SB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "ABC".
01 R PIC X(10).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION SUBSTITUTE(X3 "A" "Z" N"B" N"Y") TO R *> <<
    DISPLAY R
    STOP RUN.
