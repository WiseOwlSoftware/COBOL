*>--- conformance-case
*> id: alphanumeric_literal_forms_compared
*> rules: [FMT-8.3.3.2.2, 2014-FMT-8.3.1.2.1.1, GR-8.3.3.2.4-4,
*>    2014-GR-8.3.1.2.1.3-4, SR-8.3.3.1-p2, 2014-SR-8.3.1.2-p2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:8.3.3.2.2 and §2014:8.3.1.2.1.1. Format 1: "..." and '...'. Format 2:
*> X"..." and X'...'. Each may be without content: "If the opening and closing
*> delimiters are contiguous, the length of the literal is zero" (§2023:8.3.3.1),
*> and a hexadecimal one without digits "is a zero-length literal"
*> (§2023:8.3.3.2.4 GR4). The digits of a character and the character they give
*> are the implementor's, so the hexadecimal literals are compared with each
*> other only; they have 8 digits.
*> Fails if a form is refused, if the two quotation symbols give two values, or
*> if a literal without content has a length.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALNFORM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(3).
01 H PIC X(8).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "abc" TO A
    DISPLAY "QUOTATION MARK " A
    MOVE SPACES TO A
    MOVE 'abc' TO A
    DISPLAY "APOSTROPHE     " A
    MOVE X"41424344" TO H
    IF H = X'41424344' DISPLAY "HEXADECIMAL ALIKE" ELSE DISPLAY "HEXADECIMAL DIFFER" END-IF
    IF H = X'41424345' DISPLAY "HEXADECIMAL ALIKE" ELSE DISPLAY "HEXADECIMAL DIFFER" END-IF
    MOVE FUNCTION LENGTH("abc") TO E
    DISPLAY "LENGTH " E
    MOVE FUNCTION LENGTH('abc') TO E
    DISPLAY "LENGTH " E
    MOVE FUNCTION LENGTH("") TO E
    DISPLAY "LENGTH " E
    MOVE FUNCTION LENGTH('') TO E
    DISPLAY "LENGTH " E
    MOVE FUNCTION LENGTH(X"") TO E
    DISPLAY "LENGTH " E
    MOVE FUNCTION LENGTH(X'') TO E
    DISPLAY "LENGTH " E
    STOP RUN.
