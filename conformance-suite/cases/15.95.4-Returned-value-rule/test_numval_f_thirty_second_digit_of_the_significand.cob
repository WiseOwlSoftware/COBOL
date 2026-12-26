*>--- conformance-case
*> id: test_numval_f_thirty_second_digit_of_the_significand
*> rules: [RV-15.95.4-1, 2014-RV-15.88.3-1, 2002-RV-15.77.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> TEST-NUMVAL-F under native arithmetic (§2023:15.95.4 RV1b item 2,
*> §2014:15.88.3 RV1b NOTE 2): "the argument contains a significand longer
*> than 31 digits, and no prior error in the argument has been found, the
*> returned value is the position of the 32nd digit of the significand".
*>   PRIOR: 34 digits with a space behind the first; the character behind
*>   that space is in error before the 32nd digit is reached (item 1, NOTE
*>   1), so the value is 3.
*>   POSITION: 32 digits, with a sign before them and a point behind the
*>   tenth, so the 32nd digit is the 34th character.
*>   LIMIT: the same without its last digit has 31, so it is correct.
*> Fails if the digits are counted before the characters are looked at, or
*> if the number of the digit is given for its position.
IDENTIFICATION DIVISION.
PROGRAM-ID. TNVFD32.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P PIC 99.
01 X REDEFINES P PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TEST-NUMVAL-F(
        "1 234567890123456789012345678901234E+1") TO P
    DISPLAY "PRIOR    " X
    MOVE FUNCTION TEST-NUMVAL-F(
        "-1234567890.1234567890123456789012E+1") TO P
    DISPLAY "POSITION " X
    MOVE FUNCTION TEST-NUMVAL-F(
        "-1234567890.123456789012345678901E+1") TO P
    DISPLAY "LIMIT    " X
    STOP RUN.
