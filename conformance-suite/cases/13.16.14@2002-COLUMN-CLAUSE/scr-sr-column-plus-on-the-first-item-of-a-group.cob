*>--- conformance-case
*> id: scr-sr-column-plus-on-the-first-item-of-a-group
*> rules: [2002-SR-13.16.14.2-13, 2014-SR-13.18.14.2-13, SR-13.18.14.3-13]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-column-plus-on-the-first-item-of-a-group-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.14.2 SR13: "Neither the PLUS phrase nor the MINUS phrase shall be specified for the first elementary
*> item in a screen record." A refusal: the first elementary item of the screen record is subordinate to a group, and
*> its COLUMN clause has the PLUS phrase. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.14.2 SR13, §2023:13.18.14.3 SR13.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX021.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  SCR-G.
        10  LINE 1 COLUMN PLUS 1 VALUE "A". *> <<
        10  LINE 3 COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
