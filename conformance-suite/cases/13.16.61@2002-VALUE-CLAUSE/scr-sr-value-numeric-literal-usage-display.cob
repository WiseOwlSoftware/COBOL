*>--- conformance-case
*> id: scr-sr-value-numeric-literal-usage-display
*> rules: [2002-SR-13.16.61.2-13, 2014-SR-13.18.63.2-14, SR-13.18.63.3-15]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-value-numeric-literal-usage-display-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.61.2 SR13: "In the screen section, literal-1 shall be an alphanumeric literal if usage display is
*> specified or a national literal if usage national is specified." A refusal: the entry specifies USAGE DISPLAY and
*> its VALUE clause has a numeric literal, not an alphanumeric one. The item is numeric, so the literal is what the
*> clause's rule of a numeric item asks for (§2002:13.16.61.2 SR2, §2014:13.18.63.2 SR2, §2023:13.18.63.3 SR2), and a
*> PICTURE clause with a numeric literal is one of the six ways to describe an elementary screen item (§2002:13.15.2
*> SR7): that way is open to an entry that specifies no usage. NOTE 4 of the 2023 rule takes a numeric literal out of
*> it for one item alone, a numeric-edited one: "after conversion it is treated as though it were an alphanumeric or
*> national literal according to the specified usage". Nothing else in the program is wrong. A compiler that accepts
*> it fails.
*> The later texts have the same rule: §2014:13.18.63.2 SR14, §2023:13.18.63.3 SR15.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX053.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(2) USAGE DISPLAY VALUE 12. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
