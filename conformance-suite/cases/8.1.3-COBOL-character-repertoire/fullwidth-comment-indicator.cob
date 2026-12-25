*>--- conformance-case
*> id: fullwidth-comment-indicator
*> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: currency_sign_and_comment_indicator_of_the_repertoire
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2023:8.1.3.1 p1, §2014:8.1.2 p1, §2002:8.1.2 p1: "COBOL words, separators, picture symbols, numeric literals, the currency sign, floating
*> format indicator characters, and the content of boolean and hexadecimal literals are defined in the COBOL character repertoire."
*> The fullwidth asterisk and greater-than sign, FF0A and FF1E, which are no characters of the repertoire, stand on the marked line
*> where the floating comment indicator has to be. The line is no comment line, and THE VALUE IS 5 is no statement.
*> Fails if a compiler takes them for the comment indicator.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24INDF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC $9.
PROCEDURE DIVISION.
MAIN-P.
    ＊＞ THE VALUE IS 5  *> <<
    MOVE 5 TO X
    DISPLAY X
    STOP RUN.
