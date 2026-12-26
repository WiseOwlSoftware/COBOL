*>--- conformance-case
*> id: screen-from-table-element-without-occurs
*> rules: [SR-8.4.2.3.3-5, 2014-SR-8.4.1.2.2-5,
*>    2002-SR-8.4.1.2.2-5]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: screen-from-table-element-without-occurs-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2023:8.4.2.3.3 SR5 (§2014:8.4.1.2.2 SR5): "Each table element reference shall be subscripted except when such
*> reference appears: ... f) In the FROM, TO, or USING clause of a screen description entry when the subject of the entry
*> has an OCCURS clause."
*> WS-E is a table element. The marked screen description entry names it in its FROM clause without a subscript, and
*> neither that entry nor the group above it has an OCCURS clause, so the exception does not apply.
*> A compiler that exempts every operand of a screen description entry, without a look at the OCCURS clause, accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. SCRNOOC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-E PIC X(3) OCCURS 3 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-E. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
