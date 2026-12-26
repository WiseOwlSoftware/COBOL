*>--- conformance-case
*> id: scr-sr-using-noninteger-in-an-alphanumeric-item
*> rules: [2002-SR-13.16.59.2-2, 2014-SR-13.18.61.2-2, SR-13.18.61.3-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-using-noninteger-in-an-alphanumeric-item-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.59.2 SR2: "The category of the data item referenced by identifier-1 shall be a permissible category as
*> a sending operand in a MOVE statement where the receiving operand has the same PICTURE clause as the subject of the
*> entry." A refusal: a numeric item that is no integer is used by an alphanumeric screen item. Table 17 of
*> §2002:14.8.24.2 does not allow that move, and allows the one in the other direction, so SR1 is met and this rule is
*> not. Nothing else in the program is wrong. A compiler that checks the receiving side alone accepts it and fails.
*> The later texts have the same rule: §2014:13.18.61.2 SR2, §2023:13.18.61.3 SR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRXUSNI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-C PIC 9V9.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-C. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
