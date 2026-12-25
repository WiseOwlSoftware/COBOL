*>--- conformance-case
*> id: ord-min-national-argument-after-alphanumeric-ones
*> rules: [AR-15.72.3-3, 2014-AR-15.67.2-3, 2002-AR-15.59.2-2]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: arguments_of_one_class_of_max_and_min
*> source-format: free
*>---
*> The arguments of ORD-MIN are of one class, "with the exception that mixing
*> of arguments of alphabetic and alphanumeric classes is allowed"
*> (§2023:15.72.3 AR3, §2023:8.4.3.2.3 SR8). The third argument, NB, is
*> national and the two before it are alphanumeric. The control has the same
*> program without it.
*> Fails if the exception is taken to allow every class of characters, or if
*> only the first two arguments are compared.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGUMENT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS AB.
SPECIAL-NAMES.
    ALPHABET AB IS "A" "B".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XA PIC X VALUE "A".
01 XB PIC X VALUE "B".
01 NB PIC N VALUE N"B".
01 E PIC X.
01 R PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION MAX (XA XB) TO E
    DISPLAY "MAX     " E
    MOVE FUNCTION MIN (XA XB) TO E
    DISPLAY "MIN     " E
    MOVE FUNCTION ORD-MAX (XA XB) TO R MOVE R TO E
    DISPLAY "ORD-MAX " E
    MOVE FUNCTION ORD-MIN (XA XB NB) TO R MOVE R TO E *> <<
    DISPLAY "ORD-MIN " E
    STOP RUN.
