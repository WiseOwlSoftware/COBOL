*>--- conformance-case
*> id: scr-sr-from-a-variable-length-group
*> rules: [SR-13.18.25.3-4, 2014-SR-13.18.25.2-4]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: scr-sr-from-a-variable-length-group-control
*> requires: [A.4.2, A.4.5]
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.25.3 SR4: "Identifier-1 shall not reference a variable-length group." A refusal: the FROM clause names
*> a group that holds a dynamic-length elementary item, which makes it a variable-length group (§2023:8.5.1.12.1,
*> §2014:8.5.1.9). Nothing else in the program is wrong. A compiler that accepts it fails.
*> The earlier text has the same rule: §2014:13.18.25.2 SR4. The text of 2002 does not have it.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX043.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-G.
    05  WS-F PIC X(2).
    05  WS-D PIC X DYNAMIC LENGTH.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(5) FROM WS-G. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
