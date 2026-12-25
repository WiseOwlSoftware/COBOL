*>--- conformance-case
*> id: date-to-yyyymmdd-argument-1-with-decimals
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, 2002-SR-8.4.2.2.2-6,
*>    AR-15.23.3-1, 2014-AR-15.20.2-1, 2002-AR-15.18.2-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: integer_arguments_of_the_integer_functions
*> source-format: free
*>---
*> §2002:15.18.2 AR1: "Argument-1 shall be a positive integer less than
*> 1000000." 851003.5 is no integer (§2014:15.20.2 AR1, §2023:15.23.3 AR1;
*> §2023:8.4.3.2.3 SR8). The control has the same program with an argument
*> that the function takes.
IDENTIFICATION DIVISION.
PROGRAM-ID. INTEGERA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS AB NAB.
SPECIAL-NAMES.
    ALPHABET AB IS "A" "B"
    ALPHABET NAB FOR NATIONAL IS N"A" N"B".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC X(8).
01 R PIC 9(8).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION CHAR (2) TO E
    DISPLAY "CHAR          " E
    MOVE FUNCTION DISPLAY-OF (FUNCTION CHAR-NATIONAL (2)) TO E
    DISPLAY "CHAR-NATIONAL " E
    MOVE FUNCTION TEST-DATE-YYYYMMDD (20240229) TO R MOVE R TO E
    DISPLAY "TEST-DATE     " E
    MOVE FUNCTION TEST-DAY-YYYYDDD (2024366) TO R MOVE R TO E
    DISPLAY "TEST-DAY      " E
    MOVE FUNCTION DATE-TO-YYYYMMDD (851003.5 50 1995) TO R MOVE R TO E *> <<
    DISPLAY "DATE-TO 2     " E
    MOVE FUNCTION DATE-TO-YYYYMMDD (851003 50 1995) TO R MOVE R TO E
    DISPLAY "DATE-TO 3     " E
    MOVE FUNCTION DAY-TO-YYYYDDD (85003 50 1995) TO R MOVE R TO E
    DISPLAY "DAY-TO- 2     " E
    MOVE FUNCTION DAY-TO-YYYYDDD (85003 50 1995) TO R MOVE R TO E
    DISPLAY "DAY-TO- 3     " E
    MOVE FUNCTION YEAR-TO-YYYY (85 50 1995) TO R MOVE R TO E
    DISPLAY "YEAR-TO 2     " E
    MOVE FUNCTION YEAR-TO-YYYY (85 50 1995) TO R MOVE R TO E
    DISPLAY "YEAR-TO 3     " E
    MOVE FUNCTION YEAR-TO-YYYY (85 50 1995) TO R MOVE R TO E
    DISPLAY "YEAR-TO 1     " E
    STOP RUN.
