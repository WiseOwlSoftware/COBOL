*>--- conformance-case
*> id: table-value-of-a-group-with-a-binary-item
*> rules: [SR-13.18.63.3-16, SR-13.18.63.3-14, 2002-SR-13.16.61.2-12,
*>    2014-SR-13.18.63.2-13]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the VALUE clause of
*>    the group item G and the clause of its subordinate item Y exclude each
*>    other"}
*> control: table-value-of-a-group-with-a-binary-item-ok
*> requires: [A.3-15]
*> source-format: free
*>---
*> §2023:13.18.63.3 SR16, of the VALUE clause of a table: "Syntax rules 10,
*> 11,12,13,14,and 15 above apply." SR14: "If a VALUE clause is specified
*> at the group level, subordinate items within that group shall not be
*> described with a JUSTIFIED or SYNCHRONIZED clause, and all data items
*> subordinate to an alphanumeric group item shall be explicitly or
*> implicitly described with usage DISPLAY." (§2002:13.16.61.2 SR12 and
*> §2014:13.18.63.2 SR13 say the same.)
*> G has a VALUE clause. Y has the usage BINARY.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVUF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T.
    05  G OCCURS 2 VALUES "ABCD" FROM (1). *> <<
        10  X PIC X(2).
        10  Y PIC 9(4) USAGE BINARY. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
