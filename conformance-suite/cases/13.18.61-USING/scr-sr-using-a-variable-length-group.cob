*>--- conformance-case
*> id: scr-sr-using-a-variable-length-group
*> rules: [SR-13.18.61.3-3, 2014-SR-13.18.61.2-3]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: scr-sr-using-a-variable-length-group-control
*> requires: [A.4.2, A.4.5]
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.61.3 SR3: "Identifier-1 shall not specify a variable-length group." A refusal: the USING clause names a
*> group that holds a dynamic-length elementary item, which makes it a variable-length group (§2023:8.5.1.12.1,
*> §2014:8.5.1.9). Nothing else in the program is wrong. A compiler that accepts it fails.
*> The earlier text has the same rule: §2014:13.18.61.2 SR3. The text of 2002 does not have it.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX046.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-G.
    05  WS-F PIC X(2).
    05  WS-D PIC X DYNAMIC LENGTH.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(5) USING WS-G. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
