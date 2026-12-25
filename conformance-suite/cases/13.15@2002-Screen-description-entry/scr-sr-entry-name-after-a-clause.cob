*>--- conformance-case
*> id: scr-sr-entry-name-after-a-clause
*> rules: [2002-SR-13.15.2-1, 2014-SR-13.17.2-1, SR-13.17.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-entry-name-after-a-clause-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.15.2 SR1: "The entry-name clause, if specified, shall immediately follow level-number." A refusal: the
*> screen-name SCR-A follows the LINE clause of its entry. Nothing else in the program is wrong. A compiler that
*> accepts it fails.
*> The later texts have the same rule: §2014:13.17.2 SR1, §2023:13.17.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX003.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 SCR-A COLUMN 1 VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
