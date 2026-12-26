*>--- conformance-case
*> id: scr-sr-occurs-destination-under-depending
*> rules: [2002-SR-13.16.36.2-12, 2014-SR-13.18.38.2-13, SR-13.18.38.3-13]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-occurs-destination-under-depending-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.36.2 SR12: "The identifier representing the receiving or sending operand shall not be subordinate to
*> an OCCURS clause with the DEPENDING phrase." A refusal: the entry occurs 3 times and its TO clause names an item,
*> the receiving operand, subordinate to an entry whose OCCURS clause has the DEPENDING phrase, with the dimension
*> and the 3 occurrences of the entry. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.38.2 SR13, §2023:13.18.38.3 SR13.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX045.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9 VALUE 3.
01  WS-T.
    05  WS-G OCCURS 1 TO 3 TIMES DEPENDING ON WS-N.
        10  WS-E PIC X(3).
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 PIC X(3) OCCURS 3 TIMES TO WS-E. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
