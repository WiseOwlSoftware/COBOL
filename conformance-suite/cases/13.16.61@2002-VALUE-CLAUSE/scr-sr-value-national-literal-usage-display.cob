*>--- conformance-case
*> id: scr-sr-value-national-literal-usage-display
*> rules: [2002-SR-13.16.61.2-13, 2014-SR-13.18.63.2-14, SR-13.18.63.3-15, 2002-SR-13.16.61.2-4,
*>    2014-SR-13.18.63.2-4, SR-13.18.63.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-value-national-literal-usage-display-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.61.2 SR13: "In the screen section, literal-1 shall be an alphanumeric literal if usage display is
*> specified or a national literal if usage national is specified." A refusal: the screen item is of usage display and
*> the literal of its VALUE clause is a national literal. The VALUE clause's rule of every alphanumeric item refuses
*> the same literal (§2002:13.16.61.2 SR4, §2014:13.18.63.2 SR4, §2023:13.18.63.3 SR4; in the 2002 text: "If the item
*> is of class alphabetic or alphanumeric, literals in the VALUE clause shall be alphanumeric literals."), so this
*> entry breaks both; scr-sr-value-figurative-constant shows the screen section's rule alone. Nothing else in the
*> program is wrong. A compiler that accepts it fails.
*> The test scr-sr-value-numeric-literal-usage-display breaks the rule on the literal of the specified usage alone.
*> The later texts have the same rule: §2014:13.18.63.2 SR14, §2023:13.18.63.3 SR15.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX038.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USAGE DISPLAY VALUE N"ABC". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
