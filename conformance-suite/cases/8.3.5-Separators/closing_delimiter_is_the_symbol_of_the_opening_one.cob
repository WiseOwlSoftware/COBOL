*>--- conformance-case
*> id: closing_delimiter_is_the_symbol_of_the_opening_one
*> rules: [SR-8.3.5-5, 2014-SR-8.3.2-5, 2002-SR-8.3.2-5, SR-8.3.3.2.3-3,
*>    2002-SR-8.3.1.2.1.2-3, 2014-SR-8.3.1.2.1.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.3.5 SR5, §2014:8.3.2 SR5 and §2002:8.3.2 SR5: the closing delimiter is
*> "a quotation mark when the opening delimiter uses a quotation mark" and "an
*> apostrophe when the opening delimiter uses an apostrophe". So the other symbol
*> is a character of the content, once or twice, and two of the own symbol are
*> one character of it (§2023:8.3.3.2.3 SR3, §2023:8.3.3.5.3 SR3).
*> The alphanumeric and the national literals are written with both symbols. The
*> content of the other literals is binary or hexadecimal digits only; the tests
*> boolean-literal-closed-by-the-other-symbol and its three neighbours show the
*> delimiters of those.
*> Fails if a literal ends at the other symbol, if two of the other symbol are
*> made one, or if two of the own symbol end the literal or stay two.
IDENTIFICATION DIVISION.
PROGRAM-ID. CLOSDEL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NA PIC N(4).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "A'B"
    DISPLAY 'A"B'
    DISPLAY "A''B"
    DISPLAY 'A""B'
    DISPLAY "A""B"
    DISPLAY 'A''B'
    MOVE FUNCTION LENGTH("A'B") TO E
    DISPLAY "OTHER SYMBOL       " E
    MOVE FUNCTION LENGTH('A"B') TO E
    DISPLAY "OTHER SYMBOL       " E
    MOVE FUNCTION LENGTH("A''B") TO E
    DISPLAY "OTHER SYMBOL TWICE " E
    MOVE FUNCTION LENGTH('A""B') TO E
    DISPLAY "OTHER SYMBOL TWICE " E
    MOVE FUNCTION LENGTH("A""B") TO E
    DISPLAY "OWN SYMBOL TWICE   " E
    MOVE FUNCTION LENGTH('A''B') TO E
    DISPLAY "OWN SYMBOL TWICE   " E
    DISPLAY "NATIONAL"
    MOVE FUNCTION LENGTH(N"A'B") TO E
    DISPLAY "OTHER SYMBOL       " E
    MOVE FUNCTION LENGTH(N'A"B') TO E
    DISPLAY "OTHER SYMBOL       " E
    MOVE FUNCTION LENGTH(N"A''B") TO E
    DISPLAY "OTHER SYMBOL TWICE " E
    MOVE FUNCTION LENGTH(N'A""B') TO E
    DISPLAY "OTHER SYMBOL TWICE " E
    MOVE FUNCTION LENGTH(N"A""B") TO E
    DISPLAY "OWN SYMBOL TWICE   " E
    MOVE FUNCTION LENGTH(N'A''B') TO E
    DISPLAY "OWN SYMBOL TWICE   " E
    MOVE N'A"B' TO NA
    IF NA(1:1) = N"A" AND NA(2:1) = QUOTE AND NA(3:1) = N"B"
        DISPLAY "QUOTATION MARK IN THE CONTENT"
    END-IF
    IF NA = N"A""B" DISPLAY "THE SAME WITH THE OTHER SYMBOL" END-IF
    MOVE N"A'B" TO NA
    IF NA(1:1) = N"A" AND NA(2:1) NOT = QUOTE AND NA(3:1) = N"B"
        DISPLAY "APOSTROPHE IN THE CONTENT"
    END-IF
    IF NA = N'A''B' DISPLAY "THE SAME WITH THE OTHER SYMBOL" END-IF
    STOP RUN.
