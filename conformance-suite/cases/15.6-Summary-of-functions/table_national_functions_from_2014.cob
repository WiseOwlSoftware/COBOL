*>--- conformance-case
*> id: table_national_functions_from_2014
*> rules: [2014-RV-15.6-T22.83, RV-15.6-T21.90, 2014-RV-15.6-T22.29,
*>    RV-15.6-T21.33, 2014-RV-15.6-T22.31, RV-15.6-T21.35,
*>    2014-RV-15.6-T22.30, RV-15.6-T21.34, 2014-RV-15.6-T22.28,
*>    RV-15.6-T21.32, 2014-RV-15.6-T22.68, RV-15.6-T21.73]
*> accept: {from: 2014}
*> source-format: free
*>---
*> Table 21 of §2023:15.6 and table 22 of §2014:15.6: TRIM lists Alph1,
*> Anum1 and Nat1, and the functions of formatted dates and times Anum1 and
*> Nat1. Of a national argument-1 TRIM and the FORMATTED functions are
*> national functions.
*> DISPLAY-OF takes an argument of class national only (§2023:15.26.3 AR1),
*> so a compiler that gives one of these functions another type refuses the
*> program. NATIONAL-OF takes no national argument (§2023:15.66.3 AR1), so
*> TRIM of the alphabetic and of the alphanumeric item is no national
*> function.
*> Values:
*>   Integer date 32 is February 1, 1601, 31 days after January 1.
*>   45296 = 12 * 3600 + 34 * 60 + 56, the time 12:34:56, and back.
*>   The current date and time hold the T of their format at position 9
*>   and digits before and after it.
IDENTIFICATION DIVISION.
PROGRAM-ID. TABNAT14.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AL PIC A(5) VALUE " AB  ".
01 AN PIC X(5) VALUE " C1  ".
01 NA PIC N(5) VALUE N" D2  ".
01 NT PIC N(6) VALUE N"123456".
01 XT PIC X(6) VALUE "020001".
01 X PIC X(15).
01 E PIC ZZZZ9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION DISPLAY-OF(FUNCTION TRIM(NA)) TO X
    DISPLAY "TRIM NATIONAL " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(FUNCTION TRIM(AL))) TO X
    DISPLAY "TRIM ALPHABETIC " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(FUNCTION TRIM(AN))) TO X
    DISPLAY "TRIM ALPHANUMERIC " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION FORMATTED-DATE(N"YYYYMMDD" 32)) TO X
    DISPLAY "FORMATTED-DATE " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION FORMATTED-TIME(N"hhmmss" 45296)) TO X
    DISPLAY "FORMATTED-TIME " X
    MOVE FUNCTION DISPLAY-OF(
        FUNCTION FORMATTED-DATETIME(N"YYYYMMDDThhmmss" 32 45296)) TO X
    DISPLAY "FORMATTED-DATETIME " X
    MOVE FUNCTION DISPLAY-OF(
        FUNCTION FORMATTED-CURRENT-DATE(N"YYYYMMDDThhmmss")) TO X
    IF X (1:8) IS NUMERIC AND X (9:1) = "T" AND X (10:6) IS NUMERIC
        DISPLAY "FORMATTED-CURRENT-DATE HAS ITS FORMAT"
    ELSE
        DISPLAY "FORMATTED-CURRENT-DATE " X
    END-IF
    MOVE FUNCTION SECONDS-FROM-FORMATTED-TIME(N"hhmmss" NT) TO E
    DISPLAY "SECONDS NATIONAL " E
    MOVE FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss" XT) TO E
    DISPLAY "SECONDS ALPHANUMERIC " E
    STOP RUN.
