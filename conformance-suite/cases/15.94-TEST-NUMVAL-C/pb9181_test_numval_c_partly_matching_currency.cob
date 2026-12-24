*>--- conformance-case
*> id: pb9181_test_numval_c_partly_matching_currency
*> rules: [RV-15.94.4-1, 2014-RV-15.87.3-1, 2002-RV-15.76.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:15.94.4 RV1 (§2014:15.87.3 RV1, §2002:15.76.3 RV1): b) "if one or more characters are in error, the position of
*> the first character in error", c) otherwise LENGTH + 1, as for content that "contains valid characters but is
*> incomplete". The currency of the format is "a string of one or more characters matching character for character the
*> currency string" (§2023:15.68.3 AR4a). So a character is in error when no conforming content could have it there.
*> Each leg fails for a scan that takes the currency string whole or not at all, which reports its first character:
*>   A "EUX 5" with EUR: E and U match, X does not -> 3
*>   B "EU" with EUR: every character matches, the string is incomplete -> LENGTH + 1 = 3
*>   C "+ EUX5" with EUR: after the sign and a space -> 5
*>   D "eux" with EUR and ANYCASE -> 3; without ANYCASE the e is no E -> 1
*>   E "E UR5" with "E U": the currency string conforms, R is no digit -> 4
*>   F "EU5" with EUR: the 5 stands where the R shall -> 3
*>   G "XEUR5" with EUR: X starts no currency string -> 1
*>   H "12.5 CX": the same reading of an incomplete CR -> 7
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9181A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9(2).
01 RX REDEFINES R PIC X(2).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION TEST-NUMVAL-C("EUX 5" "EUR") TO R
    DISPLAY "A " RX
    MOVE FUNCTION TEST-NUMVAL-C("EU" "EUR") TO R
    DISPLAY "B " RX
    MOVE FUNCTION TEST-NUMVAL-C("+ EUX5" "EUR") TO R
    DISPLAY "C " RX
    MOVE FUNCTION TEST-NUMVAL-C("eux" "EUR" ANYCASE) TO R
    DISPLAY "D " RX
    MOVE FUNCTION TEST-NUMVAL-C("eux" "EUR") TO R
    DISPLAY "D " RX
    MOVE FUNCTION TEST-NUMVAL-C("E UR5" "E U") TO R
    DISPLAY "E " RX
    MOVE FUNCTION TEST-NUMVAL-C("EU5" "EUR") TO R
    DISPLAY "F " RX
    MOVE FUNCTION TEST-NUMVAL-C("XEUR5" "EUR") TO R
    DISPLAY "G " RX
    MOVE FUNCTION TEST-NUMVAL-C("12.5 CX" "EUR") TO R
    DISPLAY "H " RX
    STOP RUN.
