*>--- conformance-case
*> id: 2002-SR-13_16_59_2-2-2
*> rules: [2002-SR-13.16.59.2-2, 2014-SR-13.18.61.2-2, SR-13.18.61.3-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: 2002-SR-13_16_59_2-2-2-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.59.2 SR2: "The category of the data item referenced by identifier-1 shall be a permissible category as a
*> sending operand in a MOVE statement where the receiving operand has the same PICTURE clause as the subject of the
*> entry." A refusal: an alphanumeric-edited item is used by a numeric screen item. MOVE does not allow it as the
*> sending operand of a numeric item, and allows it as the receiving one of an integer, so SR1 is met and this rule is
*> not. A compiler that checks the receiving side alone accepts it.
*> The later texts have the same rule: §2014:13.18.61.2 SR2, §2023:13.18.61.3 SR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRUSNGCT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-C PIC XX/X.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) USING WS-C. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
