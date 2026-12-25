*>--- conformance-case
*> id: currency_sign_and_comment_indicator_of_the_repertoire
*> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of fullwidth-currency-sign-in-a-picture and fullwidth-comment-indicator: the currency sign and the floating
*> comment indicator are written in characters of the repertoire.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24CURC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC $9.
PROCEDURE DIVISION.
MAIN-P.
    *> THE VALUE IS 5
    MOVE 5 TO X
    DISPLAY X
    STOP RUN.
