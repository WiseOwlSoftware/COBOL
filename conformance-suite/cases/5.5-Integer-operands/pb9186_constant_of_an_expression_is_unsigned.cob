*>--- conformance-case
*> id: pb9186_constant_of_an_expression_is_unsigned
*> rules: [SR-5.5-1, 2014-SR-5.5-1, 2002-SR-5.4-1, SR-13.10.3-2, 2014-SR-13.10.2-2, 2002-SR-13.9.2-2,
*>    GR-13.10.4-3, 2014-GR-13.10.3-3, 2002-GR-13.9.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.10.4 GR3 (§2014:13.10.3 GR3, §2002:13.9.3 GR3): the constant of an arithmetic expression has the effect of
*> writing the integer literal of the value the expression gives. + 5, a unary operator and a literal with a space between
*> them, is an expression of the value 5; the literal 5 has no sign, and it stands where an integer-n does.
*>   A has 5 characters, B 5 elements, and the loop runs 5 times.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9186L.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS + 5.
01 A PIC X(K) VALUE "ABCDE".
01 G.
   05 B PIC X OCCURS K.
01 H REDEFINES G PIC X(5).
01 N PIC 9(2) VALUE 0.
01 NE PIC Z9.
PROCEDURE DIVISION.
MAIN.
    MOVE ALL "Z" TO G
    DISPLAY "[" A "]"
    DISPLAY "[" H "]"
    PERFORM K TIMES
        ADD 1 TO N
    END-PERFORM
    MOVE N TO NE
    DISPLAY "[" NE "]"
    STOP RUN.
