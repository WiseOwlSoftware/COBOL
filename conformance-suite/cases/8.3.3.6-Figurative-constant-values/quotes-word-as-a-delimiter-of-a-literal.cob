*>--- conformance-case
*> id: quotes-word-as-a-delimiter-of-a-literal
*> rules: [2002-GR-8.3.1.2.5.3-7, 2014-GR-8.3.1.2.5.3-7, GR-8.3.3.6.4-8]
*> flag: {kind: syntax, at: {from: 2002}, why: "the word QUOTES stands in the source text"}
*> control: quotation_mark_as_a_delimiter_of_a_literal
*> source-format: free
*>---
*> §2023:8.3.3.6.4 GR8, §2014:8.3.1.2.5.3 GR7, §2002:8.3.1.2.5.3 GR7: "The word QUOTE or QUOTES shall not be used in place of a
*> quotation symbol to bound a literal." ABCD is no word of the program but the content of the wanted literal.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24QWS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE QUOTES ABCD QUOTES TO X  *> <<
    DISPLAY "ACCEPTED"
    STOP RUN.
