*>--- conformance-case
*> id: table-value-below-redefines
*> rules: [SR-13.18.63.3-16, SR-13.18.63.3-12, 2002-SR-13.16.61.2-10,
*>    2014-SR-13.18.63.2-11]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: table-value-below-redefines-ok
*> source-format: free
*>---
*> §2023:13.18.63.3 SR16, of the VALUE clause of a table: "Syntax rules 10,
*> 11,12,13,14,and 15 above apply." SR12: "The VALUE clause shall not be
*> specified in a data description entry that contains a REDEFINES clause
*> or in an entry that is subordinate to an entry containing a REDEFINES
*> clause." (§2002:13.16.61.2 SR10 and §2014:13.18.63.2 SR11 say the same.)
*> C is subordinate to B, which has a REDEFINES clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVRF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  A PIC X(4) VALUE "ABCD".
01  B REDEFINES A.
    05  C PIC X OCCURS 4 VALUES "Z" FROM (1). *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
