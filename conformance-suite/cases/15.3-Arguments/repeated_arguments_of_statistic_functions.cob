*>--- conformance-case
*> id: repeated_arguments_of_statistic_functions
*> rules: [AR-15.3-p6, FMT-15.60.2, FMT-15.61.2, FMT-15.62.2,
*>    FMT-15.76.2, FMT-15.88.2, AR-15.88.3-1, RV-15.61.4-3,
*>    RV-15.6-T21.82, AR-15.3-p1, RV-15.88.4-1, RV-15.76.4-1,
*>    RV-15.60.4-1, RV-15.61.4-1]
*> accept: {from: 2023}
*> requires: [A.3-15, A.3-23]
*> source-format: free
*>---
*> Functions whose argument-1 may be repeated: one argument, several,
*> and a table with the subscript ALL, which stands for its elements in
*> order. C is 1 2 3 / 50 20 30, so C(2 ALL) is the second row, C(ALL
*> 1) the first column and C(ALL ALL) all six elements, the last
*> subscript varying first: 50 is the fourth.
*> §2023:15.61.4 RV3: MEDIAN orders by the rules of simple conditions,
*> so 10, -20 and 3.5 stand by algebraic value whatever their
*> descriptions: 3.5 is the middle one.
*> Fails if ALL takes another set of elements, if MEDIAN orders by
*> magnitude (10) or takes the argument in the middle place (-20).
IDENTIFICATION DIVISION.
PROGRAM-ID. REPARG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
  05 ROWS OCCURS 2.
    10 C PIC 9(2) OCCURS 3.
01 H.
  05 C PIC 9(2) OCCURS 3 VALUE 9.
01 A1 PIC S9(3) VALUE 10.
01 A2 PIC S9(5) USAGE BINARY VALUE -20.
01 A3 PIC 9V99 USAGE PACKED-DECIMAL VALUE 3.5.
01 R PIC -(4)9.9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1 TO C OF G (1 1)
    MOVE 2 TO C OF G (1 2)
    MOVE 3 TO C OF G (1 3)
    MOVE 50 TO C OF G (2 1)
    MOVE 20 TO C OF G (2 2)
    MOVE 30 TO C OF G (2 3)
    COMPUTE R ROUNDED = FUNCTION SUM(4)
    DISPLAY "SUM ONE      " R
    COMPUTE R ROUNDED = FUNCTION SUM(4 A1 A2 A3)
    DISPLAY "SUM FOUR     " R
    COMPUTE R ROUNDED = FUNCTION SUM(C OF G (2 ALL))
    DISPLAY "SUM ROW      " R
    COMPUTE R ROUNDED = FUNCTION SUM(C OF G (ALL 1))
    DISPLAY "SUM COLUMN   " R
    COMPUTE R ROUNDED = FUNCTION SUM(C OF G (ALL ALL) 1000)
    DISPLAY "SUM ALL      " R
    COMPUTE R ROUNDED = FUNCTION ORD-MAX(C OF G (ALL ALL))
    DISPLAY "PLACE OF 50  " R
    COMPUTE R ROUNDED = FUNCTION MEAN(7)
    DISPLAY "MEAN ONE     " R
    COMPUTE R ROUNDED = FUNCTION MEAN(C OF G (1 ALL) 10)
    DISPLAY "MEAN ROW, 10 " R
    COMPUTE R ROUNDED = FUNCTION MEDIAN(7)
    DISPLAY "MEDIAN ONE   " R
    COMPUTE R ROUNDED = FUNCTION MEDIAN(A1 A2 A3)
    DISPLAY "MEDIAN THREE " R
    COMPUTE R ROUNDED = FUNCTION MEDIAN(C OF G (2 ALL))
    DISPLAY "MEDIAN ROW   " R
    COMPUTE R ROUNDED = FUNCTION MIDRANGE(7)
    DISPLAY "MIDRANGE ONE " R
    COMPUTE R ROUNDED = FUNCTION MIDRANGE(A1 A2 A3)
    DISPLAY "MIDRANGE 3   " R
    COMPUTE R ROUNDED = FUNCTION MIDRANGE(C OF G (2 ALL))
    DISPLAY "MIDRANGE ROW " R
    COMPUTE R ROUNDED = FUNCTION RANGE(7)
    DISPLAY "RANGE ONE    " R
    COMPUTE R ROUNDED = FUNCTION RANGE(A1 A2 A3)
    DISPLAY "RANGE THREE  " R
    COMPUTE R ROUNDED = FUNCTION RANGE(C OF G (ALL 1))
    DISPLAY "RANGE COLUMN " R
    STOP RUN.
