*>--- conformance-case
*> id: scr-sr-integer-function-as-a-line-number
*> rules: [2002-SR-8.4.2.2.2-10, 2014-SR-8.4.2.2.2-12, SR-8.4.3.2.3-12]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-integer-function-as-a-line-number-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR10: "An integer function other than the integer form of the ABS function shall not be specified
*> where an unsigned integer is required." The LINE phrase of a DISPLAY screen statement is such a place:
*> §2002:14.8.10.2 SR3: "Identifier-2 and identifier-3 shall be unsigned integer data items."
*> The line number is FUNCTION INTEGER, an integer function that is not ABS, so the statement is refused, whatever
*> value the function returns. Nothing else in the program is wrong: the control has FUNCTION ABS there. A compiler
*> that takes any integer function fails.
*> The later texts have the same rules: §2014:8.4.2.2.2 SR12, §2023:8.4.3.2.3 SR12, §2014:14.9.10.2 SR3,
*> §2023:14.9.11.3 SR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPFNLN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        AT LINE FUNCTION INTEGER (3) *> <<
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY RESULT-GAP
    DISPLAY R1
    STOP RUN.
