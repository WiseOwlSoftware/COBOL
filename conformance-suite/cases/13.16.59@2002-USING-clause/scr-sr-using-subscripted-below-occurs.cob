*>--- conformance-case
*> id: scr-sr-using-subscripted-below-occurs
*> rules: [2002-SR-13.16.59.2-4, 2014-SR-13.18.61.2-4, SR-13.18.61.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-using-subscripted-below-occurs-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.59.2 SR4: "If the subject of this entry is subject to an OCCURS clause, identifier-1 shall be
*> specified without the subscripting normally required." A refusal: the entry has no OCCURS clause and is
*> subordinate to a group entry that has one, so it is subject to it, and its USING clause names the table element
*> with a subscript. The table has the dimension and the three occurrences of the group. Nothing else in the program
*> is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.61.2 SR4, §2023:13.18.61.3 SR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX040.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-E PIC X(3) OCCURS 3 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  OCCURS 3 TIMES LINE PLUS 1.
        10  COLUMN 1 PIC X(3) USING WS-E (1). *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
