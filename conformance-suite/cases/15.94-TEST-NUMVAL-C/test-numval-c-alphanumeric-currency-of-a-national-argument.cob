*>--- conformance-case
*> id: test-numval-c-alphanumeric-currency-of-a-national-argument
*> rules: [2002-AR-15.76.2-2, 2014-AR-15.87.2-1, AR-15.94.3-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: character_arguments_of_the_numval_functions
*> source-format: free
*>---
*> §2002:15.76.2 AR2: argument-2 "shall be of the same class as argument-1".
*> NF is national and XC alphanumeric: the other side of
*> test-numval-c-argument-2-of-another-class. §2023:15.94.3 AR1 sends to the
*> rules of NUMVAL-C. Fails in a compiler that refuses a national argument-2
*> only.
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
01 NF PIC N(3) VALUE N"F 7".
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
    MOVE FUNCTION TEST-NUMVAL-C (NF XC) TO E *> <<
    DISPLAY "TEST-NUMVAL-C 2 " E
    MOVE FUNCTION TEST-NUMVAL-F (X3) TO E
    DISPLAY "TEST-NUMVAL-F   " E
    STOP RUN.
