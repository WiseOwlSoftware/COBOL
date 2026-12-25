*>--- conformance-case
*> id: baseconvert-argument-1-not-an-integer
*> rules: [SR-8.4.3.2.3-8, AR-15.12.3-1]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: baseconvert_argument_1_not_an_integer_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, a syntax rule: "Specific rules governing the
*> number, class, category, and type of argument-1 are given for intrinsic
*> functions in the definition of that intrinsic function".
*> §2023:15.12.3 AR1 is such a rule: argument-1, "if the base specified in
*> argument-2 is less than 11, shall also be an unsigned integer data item
*> or literal". The base is the literal 2. AN is an alphanumeric item,
*> whatever its characters are; NI is an unsigned integer item.
*> 1010 in base 2 is 10, A in base 16.
IDENTIFICATION DIVISION.
PROGRAM-ID. BASARGAF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(4) VALUE "1010".
01 NI PIC 9(4) VALUE 1010.
01 B2 PIC 99 VALUE 2.
01 B16 PIC 99 VALUE 16.
01 BV PIC 99V9 VALUE 2.
01 BW PIC 99V9 VALUE 16.
01 R PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION BASECONVERT(AN 2 16) TO R *> <<
    DISPLAY "[" R "]"
    STOP RUN.
