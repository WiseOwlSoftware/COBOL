*>--- conformance-case
*> id: scr-sr-picture-without-a-source
*> rules: [2002-SR-13.15.2-7, 2014-SR-13.17.2-7, SR-13.17.3-7]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-picture-without-a-source-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.15.2 SR7: "For an elementary screen item, the associated screen description entry shall include at least
*> one of the following:" A refusal: the second elementary item has a PICTURE clause and no FROM, TO, USING or VALUE
*> clause, and no BLANK, ERASE or BELL clause. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.17.2 SR7, §2023:13.17.3 SR7.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX010.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 2 COLUMN 1 PIC X(3). *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
