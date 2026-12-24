*>--- conformance-case
*> id: pb9182_standard_mode_algebraic_range
*> rules: [2014-RV-15.39.3-1, 2014-RV-15.54.3-1]
*> accept: [2014]
*> requires: [A.3-1, arithmetic-standard-2002]
*> source-format: free
*>---
*> §2014:15.39.3 RV1 and §2014:15.54.3 RV1: the entry of a floating-point numeric-edited argument-1 shall be such that its
*> value farthest from zero passes an IN-ARITHMETIC-RANGE test, "neither farther from zero nor closer to zero than is
*> permitted for the form of an intermediate data item appropriate to the mode of arithmetic in effect"
*> (§2014:8.8.4.1.3.3 GR3l). Under ARITHMETIC IS STANDARD that item reaches 10^1000 - 10^968, 32 nines at E+999
*> (§2014:8.8.1.3.1.1). So entries of E+999 whose extreme is below 10^1000 are legal, past binary64 (native) and far below
*> decimal128 (standard-decimal):
*>   HI  PIC 9E+999 -> 9E+999            LO  PIC -9E+999 -> -9E+999
*>   MAX PIC 9.9(31)E+999 -> the item's own largest value
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9182A.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 EA PIC 9E+999.
01 EB PIC -9E+999.
01 EM PIC 9.9(31)E+999.
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION HIGHEST-ALGEBRAIC(EA) TO EA
    DISPLAY "HI=" EA
    MOVE FUNCTION LOWEST-ALGEBRAIC(EB) TO EB
    DISPLAY "LO=" EB
    MOVE FUNCTION HIGHEST-ALGEBRAIC(EM) TO EM
    DISPLAY "MAX=" EM
    STOP RUN.
