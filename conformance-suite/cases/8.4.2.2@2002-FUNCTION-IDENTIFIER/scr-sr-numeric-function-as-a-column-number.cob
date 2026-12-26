*>--- conformance-case
*> id: scr-sr-numeric-function-as-a-column-number
*> rules: [2002-SR-8.4.2.2.2-9, 2014-SR-8.4.2.2.2-11, SR-8.4.3.2.3-11]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-numeric-function-as-a-column-number-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR9: "A numeric function shall not be specified where an integer operand is required, even though a
*> particular reference of the numeric function might yield an integer value." The COLUMN phrase of a DISPLAY screen
*> statement is such a place: §2002:14.8.10.2 SR3: "Identifier-2 and identifier-3 shall be unsigned integer data items."
*> A refusal: the column number is FUNCTION SQRT of 4, a numeric function, whose value here is 2. Nothing else in the
*> program is wrong: the control has the integer form of FUNCTION ABS there. A compiler that takes the value fails.
*> The later texts have the same rules: §2014:8.4.2.2.2 SR11, §2023:8.4.3.2.3 SR11, §2014:14.9.10.2 SR3,
*> §2023:14.9.11.3 SR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPFNCN.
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
        AT COLUMN FUNCTION SQRT (4) *> <<
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY RESULT-GAP
    DISPLAY R1
    STOP RUN.
