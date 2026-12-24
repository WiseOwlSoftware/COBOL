*>--- conformance-case
*> id: pb8360_length_times_31_digit_factors
*> rules: [RV-15.50.4-3, RV-15.14.4-1, 2014-RV-15.46.3-3, 2014-RV-15.13.3-1, 2002-RV-15.39.3-3,
*>    2002-RV-15.12.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> Leg D passes the digits native arithmetic must carry; how many it carries is WiseOwl COBOL's.
*> The portable twin is
*> pb8360_length_of_a_float_function_in_an_expression.
*> kb/Work PB8360 - "the returned value is an integer equal to the length of argument-1 in alphanumeric character
*> positions" (§2023:15.50.4 RV3), and "an integer that is the length of argument-1 in number of bytes"
*> (§2023:15.14.4 RV1): an integer whatever the argument is, so an expression over the length of a function whose
*> value is a floating-point one is the expression over that integer. How long the value of SQRT is, is the
*> implementor's (§2023:15.4), so L and B hold the two lengths and each leg compares with the same expression
*> over the held integer. Each leg fails when the length is taken as a floating-point value beside the
*> fixed-point A (or when the program does not compile):
*>   A  a product inside a sum, LENGTH           B  the same, BYTE-LENGTH
*>   C  a quotient and a power                   D  a 31-digit factor, whose product passes 38 digits
*>   E  the relation of a condition              F  a reference modifier and a subscript
*>   G  the length as another function's argument
*>   H  the length of a function of several arguments, one of them floating-point
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8360LNW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-LONG.
01 A PIC 9V9 VALUE 0.1.
01 W PIC 9(31) VALUE 1234567890123456789012345678901.
01 L PIC 9(4).
01 B PIC 9(4).
01 M PIC 9(4).
01 R PIC S9(9)V9(9).
01 Q PIC S9(9)V9(9).
01 T.
   02 X PIC X OCCURS 200.
PROCEDURE DIVISION.
MAIN.
    MOVE 2 TO F
    MOVE ALL "abcdefg" TO T
    COMPUTE L = FUNCTION LENGTH(FUNCTION SQRT(F))
    COMPUTE B = FUNCTION BYTE-LENGTH(FUNCTION SQRT(F))
    COMPUTE M = FUNCTION LENGTH(FUNCTION SUM(F A))
    COMPUTE R = 1 + FUNCTION LENGTH(FUNCTION SQRT(F)) * A
    COMPUTE Q = 1 + L * A
    IF R = Q AND L > 0 DISPLAY "A OK" ELSE DISPLAY "A NO" END-IF
    COMPUTE R = 1 + FUNCTION BYTE-LENGTH(FUNCTION SQRT(F)) * A
    COMPUTE Q = 1 + B * A
    IF R = Q AND B > 0 DISPLAY "B OK" ELSE DISPLAY "B NO" END-IF
    COMPUTE R = 1 + FUNCTION LENGTH(FUNCTION SQRT(F)) / 4 + FUNCTION LENGTH(FUNCTION SQRT(F)) ** 2 * A
    COMPUTE Q = 1 + L / 4 + L ** 2 * A
    IF R = Q DISPLAY "C OK" ELSE DISPLAY "C NO" END-IF
    COMPUTE R = FUNCTION LENGTH(FUNCTION SQRT(F)) * W * W - L * W * W + A
    IF R = 0.1 DISPLAY "D OK" ELSE DISPLAY "D NO" END-IF
    IF FUNCTION LENGTH(FUNCTION SQRT(F)) * A = L * A DISPLAY "E OK" ELSE DISPLAY "E NO" END-IF
    IF T(FUNCTION LENGTH(FUNCTION SQRT(F)) * 1 + 1:2) = T(L + 1:2)
        AND X(FUNCTION BYTE-LENGTH(FUNCTION SQRT(F)) * 1 + 1) = X(B + 1)
        DISPLAY "F OK" ELSE DISPLAY "F NO" END-IF
    COMPUTE R = 1 + FUNCTION MAX(FUNCTION LENGTH(FUNCTION SQRT(F)) A) * A
    COMPUTE Q = 1 + L * A
    IF R = Q DISPLAY "G OK" ELSE DISPLAY "G NO" END-IF
    COMPUTE R = 1 + FUNCTION LENGTH(FUNCTION SUM(F A)) * A
    COMPUTE Q = 1 + M * A
    IF R = Q AND M > 0 DISPLAY "H OK" ELSE DISPLAY "H NO" END-IF
    STOP RUN.
