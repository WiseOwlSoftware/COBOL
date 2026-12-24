*>--- conformance-case
*> id: boolean_and_national_functions
*> rules: [GR-15.2-2, GR-15.2-3, AR-15.3-9, AR-15.26.3-1,
*>    RV-15.26.4-4, FMT-15.66.2, AR-15.66.3-1, RV-15.16.1-p2,
*>    RV-15.38.1-T1.2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.2 GR2: a boolean function has the class boolean and the
*> usage bit, so the value of BOOLEAN-OF-INTEGER, 16 boolean positions,
*> takes the bytes of a 16-position item of usage bit and not of one of
*> usage display. GR3: a national function has the usage national, so
*> NATIONAL-OF of three characters takes the bytes of a national item
*> of three.
*> DISPLAY-OF takes a national argument only: an elementary item, a
*> group item with GROUP-USAGE NATIONAL, a literal, and the values of
*> NATIONAL-OF, CHAR-NATIONAL and FORMATTED-CURRENT-DATE with a
*> national format, which are national by that. §2023:15.26.4 RV4: the
*> length of its value follows the number of characters in the
*> argument. NATIONAL-OF has the forms with one and two arguments, and
*> takes an alphabetic and an alphanumeric one.
*> Fails if a function has another class (the program is refused) or
*> usage.
IDENTIFICATION DIVISION.
PROGRAM-ID. BOOLNATF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B-BIT PIC 1(16) USAGE BIT.
01 B-DISP PIC 1(16) USAGE DISPLAY.
01 N3 PIC N(3) VALUE N"ABC".
01 NG GROUP-USAGE NATIONAL.
  05 NG1 PIC N(2) VALUE N"GH".
  05 NG2 PIC N VALUE N"I".
01 AL PIC A(3) VALUE "ABC".
01 AN PIC X(5) VALUE "AB1".
01 X PIC X(20).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION BOOLEAN-OF-INTEGER(5 4) = B"0101"
        DISPLAY "BOOLEAN VALUE"
    ELSE DISPLAY "BOOLEAN VALUE WRONG" END-IF
    IF FUNCTION BYTE-LENGTH(FUNCTION BOOLEAN-OF-INTEGER(5 16))
            = FUNCTION BYTE-LENGTH(B-BIT)
            AND FUNCTION BYTE-LENGTH(B-BIT)
                NOT = FUNCTION BYTE-LENGTH(B-DISP)
        DISPLAY "USAGE BIT"
    ELSE DISPLAY "USAGE BIT WRONG" END-IF
    IF FUNCTION NATIONAL-OF(AL) = N3
        DISPLAY "NATIONAL VALUE"
    ELSE DISPLAY "NATIONAL VALUE WRONG" END-IF
    IF FUNCTION BYTE-LENGTH(FUNCTION NATIONAL-OF(AL))
            = FUNCTION BYTE-LENGTH(N3)
        DISPLAY "USAGE NATIONAL"
    ELSE DISPLAY "USAGE NATIONAL WRONG" END-IF
    MOVE FUNCTION DISPLAY-OF(N3) TO X
    DISPLAY "ITEM     " X
    MOVE FUNCTION DISPLAY-OF(NG) TO X
    DISPLAY "GROUP    " X
    MOVE FUNCTION DISPLAY-OF(N"LIT.") TO X
    DISPLAY "LITERAL  " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(AN)) TO X
    DISPLAY "FUNCTION " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(AN N"?")) TO X
    DISPLAY "FUNCTION " X
    MOVE FUNCTION DISPLAY-OF(FUNCTION CHAR-NATIONAL(82)) TO X
    IF FUNCTION BYTE-LENGTH(FUNCTION CHAR-NATIONAL(82))
            = FUNCTION BYTE-LENGTH(N"Q")
        DISPLAY "CHAR-NATIONAL"
    ELSE DISPLAY "CHAR-NATIONAL WRONG" END-IF
    MOVE FUNCTION DISPLAY-OF(
        FUNCTION FORMATTED-CURRENT-DATE(N"YYYYMMDDThhmmss")) TO X
    IF X (1:8) IS NUMERIC AND X (9:1) = "T" AND X (10:6) IS NUMERIC
        DISPLAY "FORMATTED-CURRENT-DATE"
    ELSE DISPLAY "FORMATTED-CURRENT-DATE WRONG" END-IF
    MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(N3)) TO E
    DISPLAY "LENGTH " E
    MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(N"LENGTH")) TO E
    DISPLAY "LENGTH " E
    STOP RUN.
