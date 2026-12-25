*>--- conformance-case
*> id: scr-sr-using-numeric-to-alphabetic
*> rules: [2002-SR-13.16.59.2-1, 2014-SR-13.18.61.2-1, SR-13.18.61.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-using-numeric-to-alphabetic-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.59.2 SR1: "The category of the data item referenced by identifier-1 shall be a permissible category as
*> a receiving operand in a MOVE statement where the sending operand has the same PICTURE clause as the subject of
*> the entry." A refusal: the screen item is numeric and the item alphabetic, a move MOVE does not allow
*> (§2002:14.8.24.2 Table 17). MOVE does not allow the other direction either, so the entry breaks the next rule of
*> the clause too (§2002:13.16.59.2 SR2, §2014:13.18.61.2 SR2, §2023:13.18.61.3 SR2). Nothing else in the program is
*> wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.61.2 SR1, §2023:13.18.61.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX037.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-X PIC X(3) VALUE SPACES.
01  WS-N PIC 9(3) VALUE 7.
01  WS-NAT PIC N(3) VALUE N"ABC".
01  WS-C PIC A(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) USING WS-C. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
