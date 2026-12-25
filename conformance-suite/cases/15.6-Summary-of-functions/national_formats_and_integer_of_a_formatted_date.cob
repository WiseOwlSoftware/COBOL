*>--- conformance-case
*> id: national_formats_and_integer_of_a_formatted_date
*> rules: [2014-RV-15.6-T22.29, 2014-RV-15.6-T22.30, 2014-RV-15.6-T22.38,
*>    RV-15.6-T21.33, RV-15.6-T21.34, RV-15.6-T21.42]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The table of functions: the type of FORMATTED-DATE and of
*> FORMATTED-DATETIME depends on argument-1, and INTEGER-OF-FORMATTED-DATE
*> is an integer function.
*> A national format gives a national value: the value stands in a STRING
*> statement with a national item, where every operand is of class national
*> if one is (§2014:14.9.39.2 SR1). The integer stands as an argument of
*> MOD, which takes integers only (§2014:15.60.2 AR1).
*> Day 143951 is 1995-02-15, 45296 seconds are 12:34:56, and 143951 is
*> 7 * 20564 + 3.
*> Fails if a value is alphanumeric, or if the date is a numeric value that
*> is no integer.
IDENTIFICATION DIVISION.
PROGRAM-ID. NATFMT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC N(20) VALUE ALL N"*".
01 D PIC X(8) VALUE "19950215".
01 ND PIC N(8) VALUE N"19950215".
01 E PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    STRING N"<" FUNCTION FORMATTED-DATE(N"YYYYMMDD" 143951)
        DELIMITED BY SIZE INTO R
    IF R = N"<19950215***********" DISPLAY "NATIONAL DATE"
    ELSE DISPLAY "DATE WRONG" END-IF
    MOVE ALL N"*" TO R
    STRING N"<" FUNCTION FORMATTED-DATETIME(N"YYYYMMDDThhmmss" 143951 45296)
        DELIMITED BY SIZE INTO R
    IF R = N"<19950215T123456****" DISPLAY "NATIONAL DATE AND TIME"
    ELSE DISPLAY "DATE AND TIME WRONG" END-IF
    COMPUTE E = FUNCTION MOD(FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" D) 7)
    IF E = 3 DISPLAY "INTEGER" ELSE DISPLAY "INTEGER WRONG" END-IF
    COMPUTE E = FUNCTION MOD(FUNCTION INTEGER-OF-FORMATTED-DATE(N"YYYYMMDD" ND) 7)
    IF E = 3 DISPLAY "INTEGER" ELSE DISPLAY "INTEGER WRONG" END-IF
    STOP RUN.
