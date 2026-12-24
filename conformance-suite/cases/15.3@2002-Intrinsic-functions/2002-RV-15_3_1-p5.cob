*>--- conformance-case
*> id: 2002-RV-15_3_1-p5
*> rules: [2002-RV-15.3.1-p5, 2014-RV-15.4.1-p5, RV-15.4.1-p5]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:15.3.1 p5: "When native arithmetic is in effect and an equivalent arithmetic expression is specified, the value
*> returned is an implementor-defined approximation of the value of that expression." The text states no size of
*> the error, so each result is compared with the value of its expression within 10 percent: this test's reading of the
*> word approximation, wide enough for every arithmetic a compiler may choose. A function whose value under native
*> arithmetic is not that of its expression, for example a VARIANCE divided by n minus 1 (5000), prints NOT NEAR.
*> The later texts have the same rule: §2014:15.4.1 p5, §2023:15.4.1 p5.
IDENTIFICATION DIVISION.
PROGRAM-ID. NATAPPR.
OPTIONS.
    ARITHMETIC IS NATIVE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R PIC S9(7)V99.
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE R = FUNCTION MEAN (2000 4000)
    IF R > 2700 AND R < 3300 DISPLAY "MEAN NEAR 3000"
    ELSE DISPLAY "MEAN NOT NEAR 3000" END-IF
    COMPUTE R = FUNCTION SUM (1000 2000 3000)
    IF R > 5400 AND R < 6600 DISPLAY "SUM NEAR 6000"
    ELSE DISPLAY "SUM NOT NEAR 6000" END-IF
    COMPUTE R = FUNCTION RANGE (500 4500 900)
    IF R > 3600 AND R < 4400 DISPLAY "RANGE NEAR 4000"
    ELSE DISPLAY "RANGE NOT NEAR 4000" END-IF
    COMPUTE R = FUNCTION VARIANCE (100 200)
    IF R > 2250 AND R < 2750 DISPLAY "VARIANCE NEAR 2500"
    ELSE DISPLAY "VARIANCE NOT NEAR 2500" END-IF
    STOP RUN.
