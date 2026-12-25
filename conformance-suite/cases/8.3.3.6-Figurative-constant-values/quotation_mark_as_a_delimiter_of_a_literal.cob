*>--- conformance-case
*> id: quotation_mark_as_a_delimiter_of_a_literal
*> rules: [2002-GR-8.3.1.2.5.3-7, 2014-GR-8.3.1.2.5.3-7, GR-8.3.3.6.4-8]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of quote-word-as-a-delimiter-of-a-literal: the quotation mark bounds the literal, and the figurative constant is the
*> value of an item: two quotation marks.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24QMD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4).
01 Y PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ABCD" TO X
    MOVE QUOTE TO Y  *> <<
    DISPLAY X Y
    STOP RUN.
