*>--- conformance-case
*> id: test_numval_c_of_national_arguments
*> rules: [2002-AR-15.76.2-1, 2002-AR-15.76.2-2, 2002-RV-15.76.3-1,
*>    2014-RV-15.87.3-1, RV-15.94.4-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> TEST-NUMVAL-C takes an alphanumeric or a national argument-1, and an
*> argument-2 of the same class (§2002:15.76.2 AR1, §2002:15.76.2 AR2).
*> The value is 0 for a content that conforms to the rules of NUMVAL-C,
*> the position of the first character in error otherwise, and one more
*> than the length if characters are missing (§2002:15.76.3 RV1). The
*> letter X is the character in error; F, the currency string of
*> argument-2, is none, but where argument-2 is absent it is the first.
*> G has no element, so it is zero-length: the length and one is 1.
IDENTIFICATION DIVISION.
PROGRAM-ID. TNVCNAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N8 PIC N(8) VALUE N"F 1,2.50".
01 X7 PIC X(7) VALUE "$12.5CR".
01 R PIC 9.
01 X REDEFINES R PIC X.
01 N PIC 9 VALUE 0.
01 G.
  05 C PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R = FUNCTION TEST-NUMVAL-C(X7)
    DISPLAY "1 " X
    COMPUTE R = FUNCTION TEST-NUMVAL-C("$12X")
    DISPLAY "2 " X
    COMPUTE R = FUNCTION TEST-NUMVAL-C(N"$12.50")
    DISPLAY "3 " X
    COMPUTE R = FUNCTION TEST-NUMVAL-C(N"$1X")
    DISPLAY "4 " X
    COMPUTE R = FUNCTION TEST-NUMVAL-C(N8 N"F")
    DISPLAY "5 " X
    COMPUTE R = FUNCTION TEST-NUMVAL-C(N8)
    DISPLAY "6 " X
    COMPUTE R = FUNCTION TEST-NUMVAL-C("F 7" "F")
    DISPLAY "7 " X
    COMPUTE R = FUNCTION TEST-NUMVAL-C("$ +")
    DISPLAY "8 " X
    COMPUTE R = FUNCTION TEST-NUMVAL-C(G)
    DISPLAY "9 " X
    STOP RUN.
