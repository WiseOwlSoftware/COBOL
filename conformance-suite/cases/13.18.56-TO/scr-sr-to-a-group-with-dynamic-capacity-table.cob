*>--- conformance-case
*> id: scr-sr-to-a-group-with-dynamic-capacity-table
*> rules: [SR-13.18.56.3-2, 2014-SR-13.18.56.2-2]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: scr-sr-to-a-group-with-dynamic-capacity-table-control
*> requires: [A.4.2, A.4.4]
*> source-format: free
*>---
*> §2023:13.18.56.3 SR2 and §2014:13.18.56.2 SR2: "Identifier-1 shall not specify a variable-length group." The TO clause names a
*> group with a dynamic-capacity table, and such a group has "at least one dynamic-length elementary item or
*> dynamic-capacity table as a subordinate item" (§2023:8.5.1.12.1, §2014:8.5.1.9).
*> A compiler that looks for a dynamic-length elementary item only accepts the line. The text of 2002 has not the rule.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2STX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-G.
   05 WS-F PIC X(2).
   05 WS-T PIC X OCCURS DYNAMIC FROM 1 TO 3.
SCREEN SECTION.
01 SCR.
   05 LINE 1 COLUMN 1 PIC X(5) TO WS-G. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
