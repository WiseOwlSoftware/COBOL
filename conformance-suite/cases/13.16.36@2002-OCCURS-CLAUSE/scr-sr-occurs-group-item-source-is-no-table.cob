*>--- conformance-case
*> id: scr-sr-occurs-group-item-source-is-no-table
*> rules: [2002-SR-13.16.36.2-12, 2014-SR-13.18.38.2-13, SR-13.18.38.3-13]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the group entry with the OCCURS clause and the entry subordinate
*>    to it whose USING clause names an item that is no table element"}
*> control: scr-sr-occurs-group-item-source-is-no-table-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.36.2 SR12: "that screen description entry shall be part of a table with the same number of dimensions
*> and number of occurrences in each dimension as the identifier representing the receiving or sending operand" A
*> refusal: the group entry has the OCCURS clause and the USING clause of the item subordinate to it names an item
*> that is no table element. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.38.2 SR13, §2023:13.18.38.3 SR13.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX031.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  OCCURS 3 TIMES. *> <<
        10  LINE PLUS 1 COLUMN 1 PIC X(3) USING WS-A. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
