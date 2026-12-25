*>--- conformance-case
*> id: table-value-of-a-group-numeric-literal
*> rules: [SR-13.18.63.3-16, SR-13.18.63.3-13, 2002-SR-13.16.61.2-11,
*>    2014-SR-13.18.63.2-12, 2002-SR-13.16.61.2-4, 2014-SR-13.18.63.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: table-value-of-a-group-numeric-literal-ok
*> source-format: free
*>---
*> §2023:13.18.63.3 SR16, of the VALUE clause of a table: "Syntax rules 10,
*> 11,12,13,14,and 15 above apply." SR13: "If the VALUE clause is specified
*> at the group level, literal-1 shall be of the same category as the group
*> item or shall be a figurative constant that is permitted in a MOVE
*> statement to a receiving item of that category. The VALUE clause shall
*> not be specified at subordinate levels within this group."
*> (§2002:13.16.61.2 SR11 and §2014:13.18.63.2 SR12 say the same.)
*> G is an alphanumeric group item and its literal is numeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVNF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T.
    05  G OCCURS 2 VALUES 1234 FROM (1). *> <<
        10  X PIC X(2).
        10  Y PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
