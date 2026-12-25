*>--- conformance-case
*> id: unstring-group-with-a-dynamic-table
*> rules: [SR-14.9.48.3-10, 2014-SR-14.9.44.2-10]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: unstring-group-with-a-dynamic-table-control
*> requires: [A.4.4]
*> source-format: free
*>---
*> §2023:14.9.48.3 SR10: identifier-1 to identifier-5 "shall not reference a variable-length group". Such a group has "at
*> least one dynamic-length elementary item or dynamic-capacity table as a subordinate item" (§2023:8.5.1.12.1); V has the
*> table.
*> Fails if only a group with a dynamic-length elementary item is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12UDT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V.
    05 VT PIC X OCCURS DYNAMIC CAPACITY IN VC FROM 5 TO 8.
01 F.
    05 FT PIC X OCCURS 5.
01 A PIC X(4).
01 B PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "AB,CD" TO F
    UNSTRING V DELIMITED BY "," INTO A B *> <<
    DISPLAY A "|" B
    STOP RUN.
