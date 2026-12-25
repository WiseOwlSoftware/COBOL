*>--- conformance-case
*> id: scr-sr-sign-on-an-alphanumeric-screen-item
*> rules: [2002-SR-13.16.50.2-1, 2014-SR-13.18.52.2-1, SR-13.18.52.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-sign-on-an-alphanumeric-screen-item-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.50.2 SR1: "a numeric data or screen description entry whose picture character-string contains the
*> symbol 'S'" A refusal: the screen item with the SIGN clause is alphanumeric. Nothing else in the program is wrong.
*> A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.52.2 SR1, §2023:13.18.52.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX063.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) SIGN IS TRAILING USING WS-A. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
