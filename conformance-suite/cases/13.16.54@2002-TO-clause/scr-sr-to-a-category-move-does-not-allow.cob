*>--- conformance-case
*> id: scr-sr-to-a-category-move-does-not-allow
*> rules: [2002-SR-13.16.54.2-1, 2014-SR-13.18.56.2-1, SR-13.18.56.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-to-a-category-move-does-not-allow-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.54.2 SR1: "The category of identifier-1 shall be a permissible category as a receiving operand in a
*> MOVE statement where the sending operand has the same PICTURE clause as the subject of the entry." A refusal: the
*> screen item is alphanumeric-edited and the item of its TO clause numeric, a move MOVE does not allow. Nothing else
*> in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.56.2 SR1, §2023:13.18.56.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX034.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(3) VALUE 7.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(2)BX TO WS-N. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
