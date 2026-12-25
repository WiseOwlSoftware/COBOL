*>--- conformance-case
*> id: scr-sr-value-numeric-literal-without-a-picture
*> rules: [2002-SR-13.15.2-7, 2014-SR-13.17.2-7, SR-13.17.3-7, 2002-SR-13.16.61.2-13, 2014-SR-13.18.63.2-14,
*>    SR-13.18.63.3-15, 2014-SR-13.17.2-10, SR-13.17.3-10]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-value-numeric-literal-without-a-picture-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.15.2 SR7 requires of an elementary screen item one of six combinations of clauses, among them "a PICTURE
*> clause and a VALUE clause with a numeric literal" and "a VALUE clause specifying an alphanumeric, boolean, or
*> national literal". A refusal: the entry has a VALUE clause with a numeric literal and no PICTURE clause, and none
*> of the other clauses the rule lists. The VALUE clause's rule of the screen section refuses the same literal
*> (§2002:13.16.61.2 SR13, §2014:13.18.63.2 SR14, §2023:13.18.63.3 SR15: "literal-1 shall be an alphanumeric literal
*> if usage display is specified or a national literal if usage national is specified"), and the later texts let the
*> PICTURE clause be omitted only beside "an alphanumeric, boolean, or national literal that is not a zero-length
*> literal" (§2014:13.17.2 SR10, §2023:13.17.3 SR10): a numeric literal without a PICTURE clause breaks them all.
*> Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.17.2 SR7, §2023:13.17.3 SR7.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX118.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE 123. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
