*>--- conformance-case
*> id: literal-against-the-word-after-it
*> rules: [SR-8.3.5-5, 2014-SR-8.3.2-5, 2002-SR-8.3.2-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: literal_between_two_spaces_control
*> source-format: free
*>---
*> §2023:8.3.5 SR5, §2014:8.3.2 SR5 and §2002:8.3.2 SR5: "The closing delimiter
*> shall be immediately followed by one of the separators space, comma,
*> semicolon, period, right parenthesis, or closing pseudo-text delimiter."
*> Here it is followed by the word TO.
IDENTIFICATION DIVISION.
PROGRAM-ID. LITSEP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "AB"TO A *> <<
    DISPLAY A
    STOP RUN.
