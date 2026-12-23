*>--- conformance-case
*> id: pb7918_integer_argument_past_64_bits
*> rules: [DOC-A.1-90, GR-15.3-p5, 2002-DOC-B.1-69, 2014-DOC-A.1-83]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> An argument that breaks its rule gives the result the implementor defines, for a numeric function 0 (§2023:15.3; DOC-A.1-90),
*> and the alphanumeric functions one space. The size of the bad value changes nothing: BIG is past 64 bits, like NEG on the other side.
*> YEAR-TO-YYYY: argument-1 is less than 100 (§2023:15.100.3 AR1), argument-3 less than 10000 (AR4), and so is the sum of argument-2
*> and argument-3, which is also greater than 1699 (AR6).
*> FACTORIAL of BIG breaks no rule (§2023:15.36.3 AR1: "an integer greater than or equal to zero"); its value fits no receiver, as
*> that of FACTORIAL (34) fits none, so both are the size error and X keeps its 7.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7918BG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BIG PIC S9(31) VALUE 9999999999999999999999999999999.
01 NEG PIC S9(31) VALUE -9999999999999999999999999999999.
01 X PIC -(8)9.
PROCEDURE DIVISION.
    COMPUTE X = FUNCTION YEAR-TO-YYYY(5 BIG 2000) DISPLAY "YY2 " X
    COMPUTE X = FUNCTION YEAR-TO-YYYY(5 NEG 2000) DISPLAY "YY2-" X
    COMPUTE X = FUNCTION YEAR-TO-YYYY(5 BIG) DISPLAY "YY  " X
    COMPUTE X = FUNCTION YEAR-TO-YYYY(5 50 BIG) DISPLAY "YY3 " X
    COMPUTE X = FUNCTION YEAR-TO-YYYY(BIG 50 2000) DISPLAY "YY1 " X
    COMPUTE X = FUNCTION DATE-TO-YYYYMMDD(850101 BIG 2000) DISPLAY "DTY " X
    COMPUTE X = FUNCTION DAY-TO-YYYYDDD(85001 BIG 2000) DISPLAY "DAY " X
    COMPUTE X = FUNCTION DATE-OF-INTEGER(BIG) DISPLAY "DOI " X
    COMPUTE X = FUNCTION DAY-OF-INTEGER(BIG) DISPLAY "YOI " X
    COMPUTE X = FUNCTION INTEGER-OF-DATE(BIG) DISPLAY "IOD " X
    COMPUTE X = FUNCTION INTEGER-OF-DAY(BIG) DISPLAY "IOY " X
    COMPUTE X = FUNCTION FACTORIAL(NEG) DISPLAY "FAC-" X
    DISPLAY "[" FUNCTION CHAR(BIG) "]"
    MOVE 7 TO X
    COMPUTE X = FUNCTION FACTORIAL(BIG) ON SIZE ERROR DISPLAY "SIZE" END-COMPUTE DISPLAY "BIG " X
    COMPUTE X = FUNCTION FACTORIAL(34) ON SIZE ERROR DISPLAY "SIZE" END-COMPUTE DISPLAY "34  " X
    COMPUTE X = FUNCTION FACTORIAL(5) DISPLAY "5   " X
    STOP RUN.
