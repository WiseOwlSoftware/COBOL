*>--- conformance-case
*> id: literal_delimiters_and_their_neighbours
*> rules: [SR-8.3.5-5, 2014-SR-8.3.2-5, 2002-SR-8.3.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:8.3.2 item 5, §2014:8.3.2 item 5 (§2023:8.3.5 item 5).
*> PREFIXES: "The opening delimiters of literals are: a quotation symbol, the two contiguous characters B", B', N", N', X", and X',
*> the three contiguous characters BX", BX', NX", and NX'". Each prefix stands with both symbols, and the two literals are equal. The
*> literal of B is the one of BX too: the hexadecimal digit A is 1010. X"4142" gives an item the content that X'4142' has.
*> NEIGHBOURS: an opening delimiter after a space, a left parenthesis and an opening pseudo-text delimiter; a closing delimiter before
*> a space, a comma, a semicolon, a period, a right parenthesis and a closing pseudo-text delimiter.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24LDN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 1(4).
01 N PIC N(2).
01 X PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE B"1010" TO B
    IF B = B'1010' DISPLAY "B" ELSE DISPLAY "FAIL B" END-IF
    IF B = BX"A" AND B = BX'A' DISPLAY "BX" ELSE DISPLAY "FAIL BX" END-IF
    MOVE N"AB" TO N
    IF N = N'AB' DISPLAY "N" ELSE DISPLAY "FAIL N" END-IF
    MOVE NX"00410042" TO N
    IF N = NX'00410042' DISPLAY "NX" ELSE DISPLAY "FAIL NX" END-IF
    MOVE X"4142" TO X
    IF X = X'4142' DISPLAY "X" ELSE DISPLAY "FAIL X" END-IF
    DISPLAY FUNCTION UPPER-CASE("in parentheses")
    DISPLAY "SPACE" "+", "COMMA"; 'SEMICOLON'
    REPLACE ==NAMED== BY =="PSEUDO-TEXT"==.
    DISPLAY NAMED
    REPLACE OFF.
    DISPLAY "PERIOD".
    STOP RUN.
