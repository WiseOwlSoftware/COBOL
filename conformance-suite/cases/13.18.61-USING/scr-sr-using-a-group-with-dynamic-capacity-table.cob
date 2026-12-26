*>--- conformance-case
*> id: scr-sr-using-a-group-with-dynamic-capacity-table
*> rules: [SR-13.18.61.3-3, 2014-SR-13.18.61.2-3]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: scr-sr-using-a-group-with-dynamic-capacity-table-control
*> requires: [A.4.2, A.4.4]
*> source-format: free
*>---
*> §2023:13.18.61.3 SR3 and §2014:13.18.61.2 SR3: "Identifier-1 shall not specify a variable-length group." The USING clause names a
*> group with a dynamic-capacity table, and such a group has "at least one dynamic-length elementary item or
*> dynamic-capacity table as a subordinate item" (§2023:8.5.1.12.1, §2014:8.5.1.9).
*> A compiler that looks for a dynamic-length elementary item only accepts the line. The text of 2002 has not the rule.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2SUX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-G.
   05 WS-F PIC X(2).
   05 WS-T PIC X OCCURS DYNAMIC FROM 1 TO 3.
SCREEN SECTION.
01 SCR.
   05 LINE 1 COLUMN 1 PIC X(5) USING WS-G. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
