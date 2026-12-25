*>--- conformance-case
*> id: scr-sr-integer-function-as-a-line-number-control
*> rules: [2002-SR-8.4.2.2.2-10, 2014-SR-8.4.2.2.2-12, SR-8.4.3.2.3-12]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR10: "An integer function other than the integer form of the ABS function shall not be specified
*> where an unsigned integer is required." The LINE phrase of a DISPLAY screen statement is such a place:
*> §2002:14.8.10.2 SR3: "Identifier-2 and identifier-3 shall be unsigned integer data items."
*> The line number is the integer form of FUNCTION ABS, which the rule excepts: the argument is an integer, and the
*> function returns 3. The DISPLAY is successful and the NOT ON EXCEPTION phrase is executed. A compiler that refuses
*> every integer function fails, and so does one that takes the number of the argument, -3, for the line.
*> The later texts have the same rules: §2014:8.4.2.2.2 SR12, §2023:8.4.3.2.3 SR12, §2014:14.9.10.2 SR3,
*> §2023:14.9.11.3 SR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPFNLC.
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
        AT LINE FUNCTION ABS (-3)
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY RESULT-GAP
    DISPLAY R1
    STOP RUN.
