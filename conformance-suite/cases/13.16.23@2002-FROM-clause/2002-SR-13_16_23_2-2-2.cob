*>--- conformance-case
*> id: 2002-SR-13_16_23_2-2-2
*> rules: [2002-SR-13.16.23.2-2, 2014-SR-13.18.25.2-2, SR-13.18.25.3-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: 2002-SR-13_16_23_2-2-2-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.23.2 SR2: "The category of identifier-1 and literal-1 shall be a permissible category as a sending
*> operand in a MOVE statement where the receiving operand has the same PICTURE clause as the subject of the entry."
*> A refusal: an alphabetic item is the operand of the FROM clause of a numeric screen item, a move MOVE does not
*> allow (§2002:14.8.24.2 Table 17). Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.25.2 SR2, §2023:13.18.25.3 SR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX029.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-C PIC A(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) FROM WS-C. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
