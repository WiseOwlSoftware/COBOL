*>--- conformance-case
*> id: class-condition-on-a-group-with-dynamic-capacity-table
*> rules: [2014-SR-8.8.4.1.3.2-1, SR-8.8.4.4.3-1]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: class-condition-on-a-group-with-dynamic-capacity-table-control
*> requires: [A.4.4]
*> source-format: free
*>---
*> §2014:8.8.4.1.3.2 SR1: "Identifier-1 shall not reference a data item of
*> class index, object, or pointer or a variable-length group."
*> §2023:8.8.4.4.3 SR1 names the variable-length group too. Such a group has
*> "at least one dynamic-length elementary item or dynamic-capacity table as a
*> subordinate item" (§2014:8.5.1.9): V has a dynamic-capacity table and no
*> dynamic-length item.
*> Accepted by a compiler that looks only for a dynamic-length item in V.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BCDT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V.
    02 VX PIC X(3) VALUE "012".
    02 VT PIC X OCCURS DYNAMIC CAPACITY IN VC FROM 1 TO 5.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "3" TO VT(1)
    IF V IS NUMERIC DISPLAY "NUMERIC" END-IF *> <<
    STOP RUN.
