*>--- conformance-case
*> id: pb7275-baseconvert-alphanumeric-item-below-base-11
*> rules: [AR-15.12.3-1]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: baseconvert_argument_1_not_an_integer_control
*> source-format: free
*>---
*> §2023:15.12.3 AR1: argument-1, "if the base specified in argument-2 is
*> less than 11, shall also be an unsigned integer data item or literal".
*> The base is 10, the greatest below 11, and AN is an alphanumeric item,
*> which is no integer data item although it holds digits only (kb/Work
*> PB7275). Fails in a compiler that asks for an integer at the smaller
*> bases only, or that judges the content of the item.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGBASECONVANITEM.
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
    MOVE FUNCTION BASECONVERT(AN 10 16) TO R *> <<
    DISPLAY "[" R "]"
    STOP RUN.
