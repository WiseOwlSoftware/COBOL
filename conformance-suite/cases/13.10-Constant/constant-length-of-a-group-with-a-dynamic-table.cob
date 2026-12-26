*>--- conformance-case
*> id: constant-length-of-a-group-with-a-dynamic-table
*> rules: [2014-SR-13.10.2-12, SR-13.10.3-12]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: constant-length-of-a-group-with-a-dynamic-table-control
*> requires: [A.4.4]
*> source-format: free
*>---
*> §2014:13.10.2 SR12 (§2023:13.10.3 SR12): data-name-1 and data-name-2 shall not be variable-length groups.
*> §2014:8.5.1.9: a variable-length group "has at least one dynamic-length elementary item or dynamic-capacity
*> table as a subordinate item". G is one by its table T, and it holds no dynamic-length item. A compiler that
*> looks for a dynamic-length elementary item only accepts the constant.
IDENTIFICATION DIVISION.
PROGRAM-ID. CLGDT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 A PIC X(2).
   05 T PIC X OCCURS DYNAMIC.
01 K CONSTANT AS LENGTH OF G.  *> <<
01 N PIC 9(2) VALUE 0.
PROCEDURE DIVISION.
M-P.
    MOVE K TO N
    IF N = 5 DISPLAY "K IS 5" ELSE DISPLAY "K IS NOT 5" END-IF
    STOP RUN.
