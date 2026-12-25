*>--- conformance-case
*> id: table-value-of-a-boolean-item-alphanumeric
*> rules: [SR-13.18.63.3-16, SR-13.18.63.3-10, 2002-SR-13.16.61.2-6,
*>    2014-SR-13.18.63.2-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: table-value-of-a-boolean-item-alphanumeric-ok
*> source-format: free
*>---
*> §2023:13.18.63.3 SR16, of the VALUE clause of a table: "Syntax rules 10,
*> 11,12,13,14,and 15 above apply." SR10: "If the category of the subject
*> of the entry is boolean, literals in the VALUE clause shall be boolean
*> literals." (§2002:13.16.61.2 SR6 and §2014:13.18.63.2 SR6 say the same.)
*> B is boolean and its literals are alphanumeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVBF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T.
    05  B PIC 1(2) OCCURS 3 VALUES "01" "10" FROM (1). *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
