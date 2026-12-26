*>--- conformance-case
*> id: standard_native_operand_as_native
*> rules: [2002-GR-8.8.1.2-p1, 2014-GR-8.8.1.2-p1, 2002-GR-8.8.1.3-p1, 2014-GR-8.8.1.3-p1,
*>    2002-GR-8.8.4.1.1.3-p1, 2014-GR-8.8.4.1.1.3-p3,
*>    2002-SR-13.16.61.2-2]
*> accept: [2002, 2014]
*> requires: [A.3-16, A.3-22, arithmetic-standard-2002]
*> source-format: free
*>---
*> §2002:8.8.1.2 and §2014:8.8.1.2: native arithmetic "will also be in effect when the ARITHMETIC IS STANDARD clause is
*> specified and certain operations use data items as indicated in 8.8.1.3". §2002:8.8.1.3 and §2014:8.8.1.3: when an
*> item of usage "binary-char, binary-short, binary-long, binary-double, float-short, float-long, or float-extended is
*> an operand in an arithmetic expression, an arithmetic statement, the SUM clause, or certain integer and numeric
*> functions, the techniques used shall be those specified for native arithmetic". §2014:8.8.4.1.1.3
*> (§2002:8.8.4.1.1.3): with such an operand "the comparison proceeds by the rules of native arithmetic regardless of
*> the mode of arithmetic in effect".
*> SNONAT and SNOSTD are the same program but for the ARITHMETIC clause, NATIVE in one and STANDARD in the other, and
*> each operation has such an operand. What native arithmetic gives is the implementor's choice, so no result is
*> printed; that both programs use it is not his, so their results are compared: SAME on every line. Lines 1 to 7 are
*> an expression with one item of each usage, line 8 an ADD statement, line 9 the function SUM, lines 10 to 14
*> relations with the operand on the left, on the right, on both sides and by itself.
*> Fails if the STANDARD program evaluates an operation with such an operand by standard arithmetic, whose 32 digits
*> are not those of the implementor's native method.
IDENTIFICATION DIVISION.
PROGRAM-ID. SNOMAIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RN.
   05 QN PIC 9V9(30) OCCURS 9 TIMES VALUE 0.
   05 AN PIC X OCCURS 5 TIMES VALUE "?".
01 RS.
   05 QS PIC 9V9(30) OCCURS 9 TIMES VALUE 9.
   05 QA PIC X OCCURS 5 TIMES VALUE "!".
01 I  PIC 99.
01 N  PIC 99.
01 NE PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    CALL "SNONAT" USING RN
    CALL "SNOSTD" USING RS
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 9
        MOVE I TO NE
        IF QN (I) = QS (I) DISPLAY NE " SAME" ELSE DISPLAY NE " DIFFERENT" END-IF
    END-PERFORM
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
        ADD 9 I GIVING N
        MOVE N TO NE
        IF AN (I) = QA (I) DISPLAY NE " SAME" ELSE DISPLAY NE " DIFFERENT" END-IF
    END-PERFORM
    STOP RUN.
END PROGRAM SNOMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. SNONAT.
OPTIONS.
    ARITHMETIC IS NATIVE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BC USAGE BINARY-CHAR VALUE 2.
01 BS USAGE BINARY-SHORT VALUE 2.
01 BL USAGE BINARY-LONG VALUE 2.
01 BD USAGE BINARY-DOUBLE VALUE 2.
01 FS USAGE FLOAT-SHORT VALUE 0.1.
01 FL USAGE FLOAT-LONG VALUE 0.1.
01 FE USAGE FLOAT-EXTENDED VALUE 0.1.
01 T  PIC 9 VALUE 3.
01 W  PIC 9 VALUE 2.
01 D  PIC V9 VALUE 0.1.
LINKAGE SECTION.
01 RES.
   05 Q PIC 9V9(30) OCCURS 9 TIMES.
   05 A PIC X OCCURS 5 TIMES.
PROCEDURE DIVISION USING RES.
P1.
    COMPUTE Q (1) = BC / T * T
    COMPUTE Q (2) = BS / T * T
    COMPUTE Q (3) = BL / T * T
    COMPUTE Q (4) = BD / T * T
    COMPUTE Q (5) = FS + 0.1 + 0.1
    COMPUTE Q (6) = FL + 0.1 + 0.1
    COMPUTE Q (7) = FE + 0.1 + 0.1
    ADD FL 0.1 0.1 GIVING Q (8)
    COMPUTE Q (9) = FUNCTION SUM (FL 0.1 0.1)
    IF BL / T * T = W MOVE "Y" TO A (1) ELSE MOVE "N" TO A (1) END-IF
    IF W = BL / T * T MOVE "Y" TO A (2) ELSE MOVE "N" TO A (2) END-IF
    IF BL / T * T = BL MOVE "Y" TO A (3) ELSE MOVE "N" TO A (3) END-IF
    IF FL = D MOVE "Y" TO A (4) ELSE MOVE "N" TO A (4) END-IF
    IF FL + D + D = 0.3 MOVE "Y" TO A (5) ELSE MOVE "N" TO A (5) END-IF
    GOBACK.
END PROGRAM SNONAT.
IDENTIFICATION DIVISION.
PROGRAM-ID. SNOSTD.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BC USAGE BINARY-CHAR VALUE 2.
01 BS USAGE BINARY-SHORT VALUE 2.
01 BL USAGE BINARY-LONG VALUE 2.
01 BD USAGE BINARY-DOUBLE VALUE 2.
01 FS USAGE FLOAT-SHORT VALUE 0.1.
01 FL USAGE FLOAT-LONG VALUE 0.1.
01 FE USAGE FLOAT-EXTENDED VALUE 0.1.
01 T  PIC 9 VALUE 3.
01 W  PIC 9 VALUE 2.
01 D  PIC V9 VALUE 0.1.
LINKAGE SECTION.
01 RES.
   05 Q PIC 9V9(30) OCCURS 9 TIMES.
   05 A PIC X OCCURS 5 TIMES.
PROCEDURE DIVISION USING RES.
P1.
    COMPUTE Q (1) = BC / T * T
    COMPUTE Q (2) = BS / T * T
    COMPUTE Q (3) = BL / T * T
    COMPUTE Q (4) = BD / T * T
    COMPUTE Q (5) = FS + 0.1 + 0.1
    COMPUTE Q (6) = FL + 0.1 + 0.1
    COMPUTE Q (7) = FE + 0.1 + 0.1
    ADD FL 0.1 0.1 GIVING Q (8)
    COMPUTE Q (9) = FUNCTION SUM (FL 0.1 0.1)
    IF BL / T * T = W MOVE "Y" TO A (1) ELSE MOVE "N" TO A (1) END-IF
    IF W = BL / T * T MOVE "Y" TO A (2) ELSE MOVE "N" TO A (2) END-IF
    IF BL / T * T = BL MOVE "Y" TO A (3) ELSE MOVE "N" TO A (3) END-IF
    IF FL = D MOVE "Y" TO A (4) ELSE MOVE "N" TO A (4) END-IF
    IF FL + D + D = 0.3 MOVE "Y" TO A (5) ELSE MOVE "N" TO A (5) END-IF
    GOBACK.
END PROGRAM SNOSTD.
