*>--- conformance-case
*> id: word-directly-after-a-literal-delimiter
*> rules: [SR-8.3.5-5, 2014-SR-8.3.2-5, 2002-SR-8.3.2-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: literal_delimiters_and_their_neighbours
*> source-format: free
*>---
*> §2002:8.3.2 item 5, §2014:8.3.2 item 5 (§2023:8.3.5 item 5): "The closing delimiter shall be immediately followed by one of the
*> separators space, comma, semicolon, period, right parenthesis, or closing pseudo-text delimiter." The word TO follows the literal
*> without a separator.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24LDA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ABCD"TO W  *> <<
    DISPLAY "ACCEPTED"
    STOP RUN.
