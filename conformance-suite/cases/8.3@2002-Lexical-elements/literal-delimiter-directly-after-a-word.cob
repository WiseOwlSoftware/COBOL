*>--- conformance-case
*> id: literal-delimiter-directly-after-a-word
*> rules: [SR-8.3.5-5, 2014-SR-8.3.2-5, 2002-SR-8.3.2-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: literal_delimiters_and_their_neighbours
*> source-format: free
*>---
*> §2002:8.3.2 item 5, §2014:8.3.2 item 5 (§2023:8.3.5 item 5): "The opening delimiter shall be immediately preceded by a space, left
*> parenthesis, or opening pseudo-text delimiter." The literal of the DISPLAY statement follows the word without a space.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24LDB.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY"ACCEPTED".  *> <<
    STOP RUN.
