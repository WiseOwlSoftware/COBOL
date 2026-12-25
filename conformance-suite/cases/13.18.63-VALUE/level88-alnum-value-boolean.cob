*>--- conformance-case
*> id: level88-alnum-value-boolean
*> rules: [SR-13.18.63.3-10, SR-13.18.63.3-24, 2014-SR-13.18.63.2-6,
*>    2002-SR-13.16.61.2-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: level88-alnum-value-boolean-ok
*> source-format: free
*>---
*> §2023:13.18.63.3 SR24, of the VALUE clause of a condition-name: "Syntax
*> rules 10 and 17 above apply." SR10: "If the category of the subject of
*> the entry is boolean, literals in the VALUE clause shall be boolean
*> literals." (§2002:13.16.61.2 SR6 and §2014:13.18.63.2 SR6 say the same.)
*> The conditional variable is boolean and the literal is alphanumeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB09.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-B PIC 1(2).
   88 W-ON VALUE "01". *> <<
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
