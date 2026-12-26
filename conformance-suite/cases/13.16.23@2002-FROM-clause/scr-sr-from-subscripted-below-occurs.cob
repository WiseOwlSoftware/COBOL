*>--- conformance-case
*> id: scr-sr-from-subscripted-below-occurs
*> rules: [2002-SR-13.16.23.2-3, 2014-SR-13.18.25.2-3, SR-13.18.25.3-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-from-subscripted-below-occurs-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.23.2 SR3: "If the subject of this entry is subject to an OCCURS clause, identifier-1 shall be
*> specified without the subscripting normally required." A refusal: the entry has no OCCURS clause and is
*> subordinate to a group entry that has one, so it is subject to it, and its FROM clause names the table element
*> with a subscript. The table has the dimension and the three occurrences of the group. Nothing else in the program
*> is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.25.2 SR3, §2023:13.18.25.3 SR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX038.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-E PIC X(3) OCCURS 3 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  OCCURS 3 TIMES LINE PLUS 1.
        10  COLUMN 1 PIC X(3) FROM WS-E (1). *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
