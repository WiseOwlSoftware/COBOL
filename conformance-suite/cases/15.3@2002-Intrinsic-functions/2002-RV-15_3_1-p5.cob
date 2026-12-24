*>--- conformance-case
*> id: 2002-RV-15_3_1-p5
*> rules: [2002-RV-15.3.1-p5, 2014-RV-15.4.1-p5, RV-15.4.1-p5]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:15.3.1 p5: "When native arithmetic is in effect and an equivalent arithmetic expression is specified, the value
*> returned is an implementor-defined approximation of the value of that expression." The arguments are chosen so that
*> the value of each equivalent arithmetic expression is an integer, and ROUNDED removes the error of the approximation,
*> whose size is the implementor's. A function whose value under native arithmetic is not that of its expression, for
*> example a VARIANCE divided by n minus 1, prints another line.
*> The later texts have the same rule: §2014:15.4.1 p5, §2023:15.4.1 p5.
IDENTIFICATION DIVISION.
PROGRAM-ID. NATAPPR.
OPTIONS.
    ARITHMETIC IS NATIVE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R PIC -(4)9.
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE R ROUNDED = FUNCTION MEAN (2 4)
    DISPLAY "MEAN " R
    COMPUTE R ROUNDED = FUNCTION SUM (10 20 30)
    DISPLAY "SUM " R
    COMPUTE R ROUNDED = FUNCTION RANGE (5 45 9)
    DISPLAY "RANGE " R
    COMPUTE R ROUNDED = FUNCTION VARIANCE (10 20)
    DISPLAY "VARIANCE " R
    STOP RUN.
