*>--- conformance-case
*> id: scr-sr-value-alphanumeric-literal-usage-national
*> rules: [2002-SR-13.16.61.2-13, 2014-SR-13.18.63.2-14, SR-13.18.63.3-15, 2002-SR-13.16.61.2-5,
*>    2014-SR-13.18.63.2-5, SR-13.18.63.3-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-value-alphanumeric-literal-usage-national-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.61.2 SR13: "In the screen section, literal-1 shall be an alphanumeric literal if usage display is
*> specified or a national literal if usage national is specified." A refusal: the screen item is of usage national
*> and the literal of its VALUE clause is an alphanumeric literal. The VALUE clause's rule of every national item
*> refuses the same literal (§2002:13.16.61.2 SR5, §2014:13.18.63.2 SR5, §2023:13.18.63.3 SR5; in the 2002 text: "If
*> the item is of class national, literals in the VALUE clause shall be national literals."), so this entry breaks
*> both; scr-sr-value-figurative-constant shows the screen section's rule alone. Nothing else in the program is wrong.
*> A compiler that accepts it fails.
*> The test scr-sr-value-numeric-literal-usage-national breaks the rule on the literal of the specified usage alone.
*> The later texts have the same rule: §2014:13.18.63.2 SR14, §2023:13.18.63.3 SR15.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX039.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC N(3) USAGE NATIONAL VALUE "ABC". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
