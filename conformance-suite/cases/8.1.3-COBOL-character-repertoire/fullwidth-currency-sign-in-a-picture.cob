*>--- conformance-case
*> id: fullwidth-currency-sign-in-a-picture
*> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: currency_sign_and_comment_indicator_of_the_repertoire
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2023:8.1.3.1 p1, §2014:8.1.2 p1, §2002:8.1.2 p1: "COBOL words, separators, picture symbols, numeric literals, the currency sign, floating
*> format indicator characters, and the content of boolean and hexadecimal literals are defined in the COBOL character repertoire."
*> The fullwidth dollar sign, FF04, which is no character of the repertoire, stands on the marked line where the currency sign has
*> to be. It is not the currency sign of the repertoire, and no CURRENCY SIGN clause gives it a meaning.
*> Fails if a compiler takes it for the currency sign.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24CURF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC ＄9.  *> <<
PROCEDURE DIVISION.
MAIN-P.
    *> THE VALUE IS 5
    MOVE 5 TO X
    DISPLAY X
    STOP RUN.
