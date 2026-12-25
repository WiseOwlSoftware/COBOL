*>--- conformance-case
*> id: scr-sr-value-numeric-literal-beside-bell
*> rules: [2002-GR-13.15.3-3, 2014-SR-13.17.2-10, SR-13.17.3-10]
*> flag: {kind: syntax, at: {from: 2002}, why: "the clauses of the entry are in the text"}
*> control: scr-sr-value-numeric-literal-beside-bell-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.15.3 GR3: "The PICTURE clause may be omitted when an alphanumeric, boolean, or national literal is
*> specified in the VALUE clause." A refusal: the entry has a VALUE clause with a numeric literal and no PICTURE
*> clause. Its BELL clause alone is enough for an elementary screen item (§2002:13.15.2 SR7, §2014:13.17.2 SR7,
*> §2023:13.17.3 SR7), and the entry specifies no usage, so the rule of the VALUE clause on the literal of a usage
*> does not apply (§2002:13.16.61.2 SR13). Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.17.2 SR10, §2023:13.17.3 SR10.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX055.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 BELL VALUE 123. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
