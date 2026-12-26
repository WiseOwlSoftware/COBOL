*>--- conformance-case
*> id: validate_checks_sign_and_usage
*> rules: [2014-GR-13.18.60.3-3, GR-13.18.60.4-3, 2002-GR-14.8.46.3-6,
*>    2014-GR-14.9.46.3-6, 2014-GR-14.9.46.3-4, GR-14.9.50.4-4,
*>    GR-14.9.50.4-6, 2002-GR-14.8.46.3-4, 2002-GR-13.16.38.3-14,
*>    GR-13.18.40.4-15, 2014-GR-13.18.40.3-14, 2002-GR-13.16.58.3-3]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:13.18.60.4 GR3: "The VALIDATE statement may be used to check that
*> the content of a data item is compatible with any PICTURE, SIGN and
*> USAGE clauses specified in the description of the item." "Failure of
*> this check results in the setting of the data item's internal indicator
*> to invalid on format." The rule is §2014:13.18.60.3 GR3.
*> S has a separate leading sign: -12 is valid, and 123, with a digit in
*> the place of the sign, is not. N is numeric and national: the national
*> character 5 is valid, which a check of its bytes as usage display
*> refuses, and the national character x is not. The VALIDATE-STATUS items
*> show the indicators.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALSIGN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  G.
    05  S PIC S9(2) SIGN IS LEADING SEPARATE.
01  GX REDEFINES G PIC X(3).
01  H.
    05  N PIC 9 USAGE NATIONAL.
01  HX REDEFINES H PIC N.
01  MS PIC X VALIDATE-STATUS "E" WHEN ERROR ON FORMAT FOR S
        VALIDATE-STATUS "V" WHEN NO ERROR ON FORMAT FOR S.
01  MN PIC X VALIDATE-STATUS "E" WHEN ERROR ON FORMAT FOR N
        VALIDATE-STATUS "V" WHEN NO ERROR ON FORMAT FOR N.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "-12" TO GX
    VALIDATE G
    DISPLAY "-12: " MS
    MOVE "123" TO GX
    VALIDATE G
    DISPLAY "123: " MS
    MOVE N"5" TO HX
    VALIDATE H
    DISPLAY "5: " MN
    MOVE N"x" TO HX
    VALIDATE H
    DISPLAY "x: " MN
    STOP RUN.
