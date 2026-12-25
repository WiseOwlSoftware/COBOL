*>--- conformance-case
*> id: numval-c-locale-and-argument-2
*> rules: [FMT-15.68.2, 2014-FMT-15.63.1, 2002-FMT-15.55.1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: numval-c-locale-and-argument-2-control
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:15.68.2 (§2014:15.63.1, §2002:15.55.1): LOCALE and argument-2 are alternatives in one pair of brackets, of which
*> "the syntax element contained within the brackets or one of the alternatives" may be written (§2023:5.2.6.2). The marked
*> line has both.
*> Fails if the optional items are taken one after another in any number.
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCBOTH.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XF PIC X(3) VALUE "$12".
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION NUMVAL-C (XF "$" LOCALE) TO E *> <<
    DISPLAY "VALUE " E
    STOP RUN.
