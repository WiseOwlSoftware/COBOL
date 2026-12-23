*>--- conformance-case
*> id: pb5648-operation-granularity
*> rules: [2002-RV-15.68.3-3, 2014-GR-8.8.4.1.1.3-p3]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB5648 (branch review R1-1). §2002:8.8.1.3 decides the arithmetic per OPERATION: "When a data item described
*> with a usage of binary-char, binary-short, binary-long, binary-double, float-short, float-long, or float-extended is an
*> operand in an arithmetic expression, an arithmetic statement, the SUM clause, or certain integer and numeric
*> functions, the techniques used shall be those specified for native arithmetic". An operation with no such operand
*> stays standard under ARITHMETIC IS STANDARD even when another operation of the same statement is native.
*>   D / 3 * 3 = 20 with a PIC 99 D: standard, 20 / 3 is the 32-digit 6.666...6667 rounded at the standard intermediate
*>   (§2002:8.8.1.3.1), times 3 is 20 again: EQ, alone and beside an unrelated native relation (FL > 1), in an IF and in
*>   an EVALUATE WHEN after a native WHEN. BL / 3 * 3 = 20 with a BINARY-LONG BL: native (DOC-A.1-123, the quotient
*>   truncated at the working scale): NE, alone and beside the standard relation.
*>   DISPLAY of SQRT(FL) and SQRT(D) in one statement: the binary64 root of 2 and the standard 32-digit root of 20.
*>   MOVE of each: the native root lands as 1.414213562373095100000000000000, the standard one as it does alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5648G.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FL USAGE FLOAT-LONG VALUE 2.
01 BL USAGE BINARY-LONG VALUE 20.
01 D PIC 99 VALUE 20.
01 R PIC 9V9(30).
PROCEDURE DIVISION.
MAIN-PARA.
    IF D / 3 * 3 = 20 DISPLAY "ALONE STANDARD  EQ" ELSE DISPLAY "ALONE STANDARD  NE" END-IF
    IF FL > 1 AND D / 3 * 3 = 20 DISPLAY "MIXED STANDARD  EQ" ELSE DISPLAY "MIXED STANDARD  NE" END-IF
    IF BL / 3 * 3 = 20 DISPLAY "ALONE NATIVE    EQ" ELSE DISPLAY "ALONE NATIVE    NE" END-IF
    IF D / 3 * 3 = 20 AND BL / 3 * 3 = 20 DISPLAY "BOTH            T" ELSE DISPLAY "BOTH            F" END-IF
    IF BL / 3 * 3 = 20 OR D / 3 * 3 = 20 DISPLAY "EITHER          T" ELSE DISPLAY "EITHER          F" END-IF
    EVALUATE TRUE
        WHEN FL > 3 DISPLAY "EVALUATE        FL"
        WHEN D / 3 * 3 = 20 DISPLAY "EVALUATE        STANDARD EQ"
        WHEN OTHER DISPLAY "EVALUATE        OTHER"
    END-EVALUATE
    DISPLAY "SQRT " FUNCTION SQRT(FL) " " FUNCTION SQRT(D)
    MOVE FUNCTION SQRT(FL) TO R
    DISPLAY "MOVE NATIVE   " R
    MOVE FUNCTION SQRT(D) TO R
    DISPLAY "MOVE STANDARD " R
    STOP RUN.
