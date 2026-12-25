*>--- conformance-case
*> id: scr-sr-line-identifier-is-a-group
*> rules: [2002-SR-13.16.33.2-12, 2014-SR-13.18.35.2-12, SR-13.18.35.3-12]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-line-identifier-is-a-group-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.33.2 SR12: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an elementary unsigned integer data item." A refusal: the item of the LINE clause is a group that holds
*> one unsigned integer, and a group is not elementary. Nothing else in the program is wrong. A compiler that accepts
*> it fails.
*> The later texts have the same rule: §2014:13.18.35.2 SR12, §2023:13.18.35.3 SR12.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX060.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-G.
    05  WS-D PIC 9(2) VALUE 5.
SCREEN SECTION.
01  SCR.
    05  LINE WS-G COLUMN 1 VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
