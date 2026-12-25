*>--- conformance-case
*> id: scr-sr-from-a-literal-move-does-not-allow
*> rules: [2002-SR-13.16.23.2-2, 2014-SR-13.18.25.2-2, SR-13.18.25.3-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-from-a-literal-move-does-not-allow-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.23.2 SR2: "The category of identifier-1 and literal-1 shall be a permissible category as a sending
*> operand in a MOVE statement where the receiving operand has the same PICTURE clause as the subject of the entry." A
*> refusal: the FROM clause holds the numeric literal 1.5, which is no integer, and the screen item is alphanumeric, a
*> move MOVE does not allow. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.25.2 SR2, §2023:13.18.25.3 SR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX066.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) FROM 1.5. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
