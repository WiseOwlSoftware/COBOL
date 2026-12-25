*>--- conformance-case
*> id: numval_c_letters_and_decimal_comma
*> rules: [AR-15.68.3-1, AR-15.68.3-4, 2014-AR-15.63.2-1,
*>    2014-AR-15.63.2-5]
*> accept: {from: 2014}
*> source-format: free
*>---
*> NUMVAL-C without LOCALE (§2023:15.68.3 AR4): CR and DB may be written
*> in capital and small letters, in an alphanumeric and in a national
*> argument; leading and trailing spaces do not count; the comma groups
*> the digits.
*> In the second program DECIMAL-POINT IS COMMA exchanges the comma and
*> the period: 1.234,5 is not 1,2345, and in 1,234.5 the comma is the
*> decimal separator, so the period, the seventh character, is in error.
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCLET.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC -(5)9.99.
01 X PIC X(18) VALUE "  $ 1,234.56 cR   ".
01 N PIC N(8) VALUE N" $7.5dB ".
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION NUMVAL-C(X) TO E DISPLAY "1 " E
    MOVE FUNCTION NUMVAL-C("$2.5Db") TO E DISPLAY "2 " E
    MOVE FUNCTION NUMVAL-C(N"$3.25") TO E DISPLAY "3 " E
    MOVE FUNCTION NUMVAL-C(N"$3.25cr") TO E DISPLAY "4 " E
    MOVE FUNCTION NUMVAL-C(N) TO E DISPLAY "5 " E
    CALL "NVCCOMMA"
    STOP RUN.
END PROGRAM NVCLET.
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCCOMMA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC -(5)9,99.
01 P PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION NUMVAL-C("$1.234,5") TO E DISPLAY "6 " E
    MOVE FUNCTION NUMVAL-C(N"$1.234,5CR") TO E DISPLAY "7 " E
    MOVE FUNCTION TEST-NUMVAL-C("$1,234.5") TO P DISPLAY "8 " P
    GOBACK.
END PROGRAM NVCCOMMA.
