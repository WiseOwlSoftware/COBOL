*>--- conformance-case
*> id: scr-sr-column-identifier-is-a-group
*> rules: [2002-SR-13.16.14.2-12, 2014-SR-13.18.14.2-12, SR-13.18.14.3-12]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-column-identifier-is-a-group-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.14.2 SR12: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an elementary unsigned integer data item." A refusal: the item of the COLUMN clause is a group that
*> holds one unsigned integer, and a group is not elementary. Nothing else in the program is wrong. A compiler that
*> accepts it fails.
*> The later texts have the same rule: §2014:13.18.14.2 SR12, §2023:13.18.14.3 SR12.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX059.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-G.
    05  WS-D PIC 9(2) VALUE 5.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN WS-G VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
