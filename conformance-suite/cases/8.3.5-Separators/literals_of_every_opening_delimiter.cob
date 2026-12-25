*>--- conformance-case
*> id: literals_of_every_opening_delimiter
*> rules: [SR-8.3.5-5, 2014-SR-8.3.2-5, 2002-SR-8.3.2-5, SR-8.3.3.1-p3,
*>    2014-SR-8.3.1.2-p3, 2002-SR-8.3.1.2-p3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.3.5 SR5, §2014:8.3.2 SR5 and §2002:8.3.2 SR5: the opening delimiters
*> are a quotation symbol, B, N, X, BX and NX with one, and the symbol is the
*> quotation mark or the apostrophe. Each is written with both.
*> §2023:8.3.3.1, §2014:8.3.1.2 and §2002:8.3.1.2: the hexadecimal digits of the
*> three hexadecimal formats are 0 to 9 and A to F. All sixteen are written in
*> each. A digit of a boolean literal is four bits; what the others stand for is
*> the implementor's, so a literal is compared with one of another last digit.
*> Their 16 and 24 digits are whole characters of 2, 4 or 8 digits.
*> Fails if a delimiter or a digit is refused, if the two symbols give two
*> values, or if a digit is dropped.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPENDEL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(2).
01 BO PIC 1(4).
01 NA PIC N(2).
01 HA PIC X(8).
01 HB PIC 1(64).
01 HN PIC N(12).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "AB" TO AN
    IF AN = 'AB' DISPLAY "ALPHANUMERIC" END-IF
    MOVE B"0110" TO BO
    IF BO = B'0110' DISPLAY "BOOLEAN" END-IF
    MOVE N"AB" TO NA
    IF NA = N'AB' DISPLAY "NATIONAL" END-IF
    MOVE X"0123456789ABCDEF" TO HA
    IF HA = X'0123456789ABCDEF' DISPLAY "HEXADECIMAL ALPHANUMERIC" END-IF
    IF HA NOT = X'0123456789ABCDEE' DISPLAY "  ANOTHER DIGIT" END-IF
    MOVE BX"0123456789ABCDEF" TO HB
    IF HB = BX'0123456789ABCDEF' DISPLAY "HEXADECIMAL BOOLEAN" END-IF
    IF HB = B"0000000100100011010001010110011110001001101010111100110111101111"
        DISPLAY "  FOUR BITS A DIGIT"
    END-IF
    MOVE NX"000ABCDE0001F34500026789" TO HN
    IF HN = NX'000ABCDE0001F34500026789' DISPLAY "HEXADECIMAL NATIONAL" END-IF
    IF HN NOT = NX'000ABCDE0001F34500026788' DISPLAY "  ANOTHER DIGIT" END-IF
    STOP RUN.
