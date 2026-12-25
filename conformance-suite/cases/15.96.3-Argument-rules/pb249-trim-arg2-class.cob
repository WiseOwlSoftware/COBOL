*>--- conformance-case
*> id: pb249-trim-arg2-class
*> rules: [AR-15.96.3-2]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: pb249-trim-arg2-class-control
*> source-format: free
*>---
*> X3 is alphanumeric, so argument-2 "shall be a single character that is
*> either class alphabetic or class alphanumeric" (§2023:15.96.3 AR2), and
*> the format repeats argument-2 (§2023:15.96.2). The first argument-2 of
*> the marked line is alphanumeric and the second one national (kb/Work
*> PB249). A compiler that checks the class of the first one only accepts
*> it.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGTRIMARG2C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "ABC".
01 R PIC X(10).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TRIM(X3 "A" N"C") TO R *> <<
    DISPLAY R
    STOP RUN.
