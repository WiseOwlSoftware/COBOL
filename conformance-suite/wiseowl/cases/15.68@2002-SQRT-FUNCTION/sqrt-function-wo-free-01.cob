*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5648-native-operand-before-2002
*> rules: [2002-RV-15.68.3-3]
*> portable: unverified
*>---
*> kb/Work PB5648. Native arithmetic stays in force under ARITHMETIC IS STANDARD for an operation with a BINARY-LONG or
*> FLOAT-LONG operand (§2002:8.8.1.3); the OPTIONS paragraph, its ARITHMETIC clause and those usages are COBOL-2002
*> introductions, so a COBOL-85 program that writes them is refused: the program of the 2002 test
*> pb5648-native-operand-under-standard in miniature.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5648B.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BL USAGE BINARY-LONG VALUE 20.
01 R PIC 9V9(30).
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE R = BL / 3
    DISPLAY R
    STOP RUN.
*>--- test
*> id: pb5648-native-operand-under-standard
*> rules: [2002-RV-15.68.3-3]
*> accept: [2002]
*> portable: unverified
*>---
*> kb/Work PB5648. §2002:8.8.1.3: "When a data item described with a usage of binary-char, binary-short, binary-long,
*> binary-double, float-short, float-long, or float-extended is an operand in an arithmetic expression, an arithmetic
*> statement, the SUM clause, or certain integer and numeric functions, the techniques used shall be those specified for
*> native arithmetic"; §2002:8.8.1.2: native arithmetic "will also be in effect when the ARITHMETIC IS STANDARD clause is
*> specified and certain operations use data items as indicated in 8.8.1.3". The native technique is WiseOwl's own
*> (docs/CONFORMANCE.md DOC-A.1-123: a scaled Int128 intermediate; IEEE binary64 for a floating-point operand), so the
*> native legs pin that determination; the standard legs are the 2002 standard intermediate data item.
*>   SQRT of a FLOAT-LONG 2 and of a BINARY-LONG 2: native (§2002:15.68.3 RV3, "the approximation"): the binary64 root
*>   1.4142135623730951, landed in PIC 9V9(30) as 1.414213562373095100000000000000. Before the fix both took the
*>   standard root below.
*>   SQRT of a PIC 9 2: standard (§2002:15.68.3 RV2, "the exact square root of argument-1 truncated to 32 digits"):
*>   1.4142135623730950488016887242096, rounded to 31 digits when moved without ROUNDED (§2002:8.8.1.3.1.3):
*>   1.414213562373095048801688724210.
*>   20 / 3 with a PIC 99 dividend: standard, 6.6666666666666666666666666666666 (32 digits) rounded to 31 at the move:
*>   6.666666666666666666666666666667. With a BINARY-LONG dividend, COMPUTE and DIVIDE alike: native, whose quotient
*>   is truncated at the working scale and rounded once at the final transfer (DOC-A.1-123), here without ROUNDED:
*>   6.666666666666666666666666666666.
*>   A statement's own operations decide its arithmetic, never the statements nested in it: the IF whose relation has a
*>   BINARY-LONG operand runs its nested standard COMPUTE by standard arithmetic, and the IF whose relation is all
*>   fixed-point runs its nested COMPUTE of a FLOAT-LONG root natively.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5648N.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FL USAGE FLOAT-LONG VALUE 2.
01 BL USAGE BINARY-LONG VALUE 2.
01 B20 USAGE BINARY-LONG VALUE 20.
01 DD PIC 9 VALUE 2.
01 D20 PIC 99 VALUE 20.
01 R PIC 9V9(30).
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE R = FUNCTION SQRT(FL)
    DISPLAY "SQRT FLOAT-LONG  " R
    COMPUTE R = FUNCTION SQRT(BL)
    DISPLAY "SQRT BINARY-LONG " R
    COMPUTE R = FUNCTION SQRT(DD)
    DISPLAY "SQRT DISPLAY     " R
    COMPUTE R = D20 / 3
    DISPLAY "COMPUTE DISPLAY  " R
    COMPUTE R = B20 / 3
    DISPLAY "COMPUTE BINARY   " R
    DIVIDE B20 BY 3 GIVING R
    DISPLAY "DIVIDE BINARY    " R
    DIVIDE D20 BY 3 GIVING R
    DISPLAY "DIVIDE DISPLAY   " R
    IF BL > 1
        COMPUTE R = FUNCTION SQRT(DD)
        DISPLAY "NESTED STANDARD  " R
    END-IF
    IF DD > 1
        COMPUTE R = FUNCTION SQRT(FL)
        DISPLAY "NESTED NATIVE    " R
    END-IF
    GOBACK.
END PROGRAM PB5648N.
*>--- test
*> id: pb5648-operation-granularity
*> rules: [2002-RV-15.68.3-3]
*> accept: [2002]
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
    GOBACK.
END PROGRAM PB5648G.
