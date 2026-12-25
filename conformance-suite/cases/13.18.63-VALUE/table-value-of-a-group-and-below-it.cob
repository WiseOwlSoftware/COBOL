*>--- conformance-case
*> id: table-value-of-a-group-and-below-it
*> rules: [SR-13.18.63.3-16, SR-13.18.63.3-13, 2002-SR-13.16.61.2-11,
*>    2014-SR-13.18.63.2-12]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the VALUE clause of
*>    the group item G and the clause of its subordinate item Y exclude each
*>    other"}
*> control: table-value-of-a-group-and-below-it-ok
*> source-format: free
*>---
*> §2023:13.18.63.3 SR16, of the VALUE clause of a table: "Syntax rules 10,
*> 11,12,13,14,and 15 above apply." SR13: "If the VALUE clause is specified
*> at the group level, literal-1 shall be of the same category as the group
*> item or shall be a figurative constant that is permitted in a MOVE
*> statement to a receiving item of that category. The VALUE clause shall
*> not be specified at subordinate levels within this group."
*> (§2002:13.16.61.2 SR11 and §2014:13.18.63.2 SR12 say the same.)
*> G has a VALUE clause and so has Y, which is subordinate to it.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVVF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T.
    05  G OCCURS 2 VALUES "ABCD" FROM (1). *> <<
        10  X PIC X(2).
        10  Y PIC X(2) VALUE "ZZ". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
