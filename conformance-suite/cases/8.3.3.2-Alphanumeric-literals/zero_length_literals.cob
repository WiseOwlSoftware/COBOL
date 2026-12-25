*>--- conformance-case
*> id: zero_length_literals
*> rules: [SR-8.3.3.1-p2, 2014-SR-8.3.1.2-p2, FMT-8.3.3.2.2, GR-8.3.3.2.4-3, 2014-GR-8.3.1.2.1.3-3,
*>    GR-8.3.3.2.4-4, 2014-GR-8.3.1.2.1.3-4, GR-8.3.3.5.4-3, 2014-GR-8.3.1.2.4.3-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:8.3.3.1 p2, §2014:8.3.1.2 p2: "If the opening and closing delimiters are contiguous, the length of the literal is zero, and
*> it is known as a zero-length literal." §2023:8.3.3.2.4 GR3 and GR4, §2014:8.3.1.2.1.3 GR3 and GR4: without character-1 or
*> hexadecimal-sequence-1 the literal is a zero-length literal; §2023:8.3.3.5.4 GR3, §2014:8.3.1.2.4.3 GR3: so is a national one.
*> Each literal is written with both quotation symbols. Its length is given by FUNCTION LENGTH, the number of its character
*> positions; the value is compared with zero, and a literal with one character shows that the comparison is not true always.
*> The last line has a zero-length literal between two others: no data is transferred for it.
*> Fails if a delimiter pair has the length 1, or if two contiguous delimiters are refused or taken as one quotation symbol.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24ZLL.
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION LENGTH('A') = 0 DISPLAY "ONE ZERO" ELSE DISPLAY "ONE NOT ZERO" END-IF
    IF FUNCTION LENGTH("") = 0 DISPLAY "QUOTATION MARKS" ELSE DISPLAY "FAIL 1" END-IF
    IF FUNCTION LENGTH('') = 0 DISPLAY "APOSTROPHES" ELSE DISPLAY "FAIL 2" END-IF
    IF FUNCTION LENGTH(X"") = 0 DISPLAY "HEX QUOTATION MARKS" ELSE DISPLAY "FAIL 3" END-IF
    IF FUNCTION LENGTH(X'') = 0 DISPLAY "HEX APOSTROPHES" ELSE DISPLAY "FAIL 4" END-IF
    IF FUNCTION LENGTH(N"") = 0 DISPLAY "NATIONAL QUOTATION MARKS" ELSE DISPLAY "FAIL 5" END-IF
    IF FUNCTION LENGTH(N'') = 0 DISPLAY "NATIONAL APOSTROPHES" ELSE DISPLAY "FAIL 6" END-IF
    DISPLAY 'LEFT' '' "RIGHT"
    STOP RUN.
