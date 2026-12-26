*>--- conformance-case
*> id: scr-sr-line-plus-on-the-first-item-of-a-group
*> rules: [2002-SR-13.16.33.2-13, 2014-SR-13.18.35.2-13, SR-13.18.35.3-13]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-line-plus-on-the-first-item-of-a-group-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.33.2 SR13: "Neither the PLUS phrase nor the MINUS phrase shall be specified for the first elementary
*> item in a screen record." A refusal: the first elementary item of the screen record is subordinate to a group of
*> the record, and its LINE clause has the PLUS phrase. Nothing else in the program is wrong. A compiler that asks the
*> rule of the items directly under the record alone accepts it and fails. The later texts have the same rule:
*> §2014:13.18.35.2 SR13, §2023:13.18.35.3 SR13.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRXGRPL.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  SCR-G.
        10  LINE PLUS 1 COLUMN 1 VALUE "A". *> <<
    05  LINE 3 COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
