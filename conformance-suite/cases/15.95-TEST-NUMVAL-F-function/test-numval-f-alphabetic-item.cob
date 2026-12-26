*>--- conformance-case
*> id: test-numval-f-alphabetic-item
*> rules: [AR-15.95.3-1, 2014-AR-15.88.2-1]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The argument rule states the class of an argument, and SR8
*>    of the function-identifier sends to it"}
*> control: character_arguments_of_the_numval_functions
*> source-format: free
*>---
*> §2014:15.88.2 AR1 and §2023:15.95.3 AR1: argument-1 of TEST-NUMVAL-F shall be
*> "an alphanumeric or national literal or a data item of class
*> alphanumeric or national". A3 is an alphabetic item, and its class is
*> alphabetic (§2014:8.5.2 Table 3, §2023:8.5.2.1 Table 2).
*> The 2002 text lets an alphabetic item stand for an alphanumeric one
*> (§2002:8.5.2.1), so the program is flagged from 2014 on. The control
*> has the same program with an alphanumeric argument.
IDENTIFICATION DIVISION.
PROGRAM-ID. CHARACTE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "2.5".
01 N3 PIC 9V9 VALUE 2.5.
01 A3 PIC A(3) VALUE "ABC".
01 NC PIC N VALUE N"F".
01 XC PIC X VALUE "F".
01 XF PIC X(3) VALUE "F 7".
01 E PIC 9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION NUMVAL (X3) TO E
    DISPLAY "NUMVAL          " E
    MOVE FUNCTION NUMVAL-C (X3) TO E
    DISPLAY "NUMVAL-C        " E
    MOVE FUNCTION NUMVAL-C (XF XC) TO E
    DISPLAY "NUMVAL-C 2      " E
    MOVE FUNCTION NUMVAL-F (X3) TO E
    DISPLAY "NUMVAL-F        " E
    MOVE FUNCTION TEST-NUMVAL (X3) TO E
    DISPLAY "TEST-NUMVAL     " E
    MOVE FUNCTION TEST-NUMVAL-C (X3) TO E
    DISPLAY "TEST-NUMVAL-C   " E
    MOVE FUNCTION TEST-NUMVAL-C (XF XC) TO E
    DISPLAY "TEST-NUMVAL-C 2 " E
    MOVE FUNCTION TEST-NUMVAL-F (A3) TO E *> <<
    DISPLAY "TEST-NUMVAL-F   " E
    STOP RUN.
