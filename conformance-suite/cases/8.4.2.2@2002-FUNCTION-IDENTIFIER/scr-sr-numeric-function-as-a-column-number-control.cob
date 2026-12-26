*>--- conformance-case
*> id: scr-sr-numeric-function-as-a-column-number-control
*> rules: [2002-SR-8.4.2.2.2-9, 2014-SR-8.4.2.2.2-11, SR-8.4.3.2.3-11]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR9: "A numeric function shall not be specified where an integer operand is required, even though a
*> particular reference of the numeric function might yield an integer value." §2002:14.8.10.2 SR3: "Identifier-2 and
*> identifier-3 shall be unsigned integer data items." The legal side: the column number is FUNCTION ABS of an integer,
*> whose integer form §2002:8.4.2.2.2 SR10 admits where an unsigned integer is required. Its value is 2, the DISPLAY is
*> successful and the NOT ON EXCEPTION phrase is executed. A compiler that refuses every function fails.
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
        AT COLUMN FUNCTION ABS (-2)
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY RESULT-GAP
    DISPLAY R1
    STOP RUN.
