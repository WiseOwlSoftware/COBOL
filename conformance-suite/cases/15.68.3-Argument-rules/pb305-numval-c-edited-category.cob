*>--- conformance-case
*> id: pb305-numval-c-edited-category
*> rules: [AR-15.68.3-1, 2014-AR-15.63.2-1, 2002-AR-15.55.2-1,
*>    AR-15.68.3-2]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: character_arguments_of_the_numval_functions
*> source-format: free
*>---
*> §2023:15.68.3 AR1: "Argument-1 shall be of category alphanumeric or
*> national." ED is of category numeric-edited and of class alphanumeric
*> (§2023:8.5.2.1), so argument-2, which is asked to be "of the same class
*> as argument-1" (AR2), is right and argument-1 alone is wrong (kb/Work
*> PB305). Fails in a compiler that asks for the class of argument-1.
IDENTIFICATION DIVISION.
PROGRAM-ID. CHARACTE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "2.5".
01 N3 PIC 9V9 VALUE 2.5.
01 NC PIC N VALUE N"F".
01 XC PIC X VALUE "F".
01 XF PIC X(3) VALUE "F 7".
01 E PIC 9.9.
01 ED PIC ZZ9 VALUE "  7".
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION NUMVAL (X3) TO E
    DISPLAY "NUMVAL          " E
    MOVE FUNCTION NUMVAL-C (X3) TO E
    DISPLAY "NUMVAL-C        " E
    MOVE FUNCTION NUMVAL-C (ED XC) TO E *> <<
    DISPLAY "NUMVAL-C 2      " E
    MOVE FUNCTION NUMVAL-F (X3) TO E
    DISPLAY "NUMVAL-F        " E
    MOVE FUNCTION TEST-NUMVAL (X3) TO E
    DISPLAY "TEST-NUMVAL     " E
    MOVE FUNCTION TEST-NUMVAL-C (X3) TO E
    DISPLAY "TEST-NUMVAL-C   " E
    MOVE FUNCTION TEST-NUMVAL-C (XF XC) TO E
    DISPLAY "TEST-NUMVAL-C 2 " E
    MOVE FUNCTION TEST-NUMVAL-F (X3) TO E
    DISPLAY "TEST-NUMVAL-F   " E
    STOP RUN.
