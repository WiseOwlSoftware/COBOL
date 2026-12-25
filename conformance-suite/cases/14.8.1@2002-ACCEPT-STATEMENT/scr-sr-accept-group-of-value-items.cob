*>--- conformance-case
*> id: scr-sr-accept-group-of-value-items
*> rules: [2002-SR-14.8.1.2-4, 2014-SR-14.9.1.2-4, SR-14.9.1.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-accept-group-of-value-items-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.1.2 SR4: "Screen-name-1 may reference a group item containing screen items with FROM or VALUE clauses
*> only if the group also contains screen items with TO or USING clauses." A refusal: the ACCEPT statement names a
*> group whose only screen item has a VALUE clause, and the group holds no item with a TO or USING clause. Nothing
*> else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:14.9.1.2 SR4, §2023:14.9.1.3 SR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX048.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "ABC".
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT SCR *> <<
    DISPLAY "ACCEPTED"
    STOP RUN.
