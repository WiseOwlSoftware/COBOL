*>--- conformance-case
*> id: literal-against-the-word-before-it
*> rules: [SR-8.3.5-5, 2014-SR-8.3.2-5, 2002-SR-8.3.2-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: literal_between_two_spaces_control
*> source-format: free
*>---
*> §2023:8.3.5 SR5, §2014:8.3.2 SR5 and §2002:8.3.2 SR5: "The opening delimiter
*> shall be immediately preceded by a space, left parenthesis, or opening
*> pseudo-text delimiter." Here it is preceded by the word MOVE.
IDENTIFICATION DIVISION.
PROGRAM-ID. LITSEP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE"AB" TO A *> <<
    DISPLAY A
    STOP RUN.
