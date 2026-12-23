*>--- conformance-case
*> id: pb7931_combined_datetime_native_long_fraction
*> rules: [RV-15.17.4-1]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7931 - COMBINED-DATETIME under native arithmetic with an
*> argument-2 of 31 fraction digits. 15.17.4 RV1 (2014: 15.16.3 RV1): the
*> value is argument-1 + (argument-2 / 100000) = 150000 + .5 / 100000 =
*> 150000.000005, which the receiver holds, so 14.7.5 gives no size error
*> condition. A processor that scales argument-2 by five more digits in a
*> 38-digit carrier loses argument-1 and raises one.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7931N.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC 9(6) VALUE 150000.
01 H PIC V9(31) VALUE 0.5.
01 G PIC 9(6).9(8).
PROCEDURE DIVISION.
MAIN.
    COMPUTE G = FUNCTION COMBINED-DATETIME(D H)
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY G
    END-COMPUTE
    MOVE 0 TO G
    MOVE FUNCTION COMBINED-DATETIME(D H) TO G
    DISPLAY G
    STOP RUN.
