*>--- conformance-case
*> id: pb9185_signed_floating_literals_in_expressions
*> rules: [SR-8.3.3.3.3-4, 2014-SR-8.3.1.2.2.2-4, 2002-SR-8.3.1.2.2.2-4,
*>    2002-GR-8.3.1.2.2.2-5, GR-8.3.3.3.3-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.3.3.3.3 SR4 (§2014:8.3.1.2.2.2 SR4, §2002:8.3.1.2.2.2 SR4) forbids a negative sign in a floating-point literal
*> of value zero. It forbids no other one, and a unary operator, which a space follows (§2023:8.7.1), is no part of the
*> literal after it.
*> The rule is about a significand whose digits are all zero. That of 5 and of 6 has a zero in front and another digit, so
*> its minus sign (5) and that of its exponent (6) are legal.
*> §2023:8.3.3.3.3 GR5 (§2002:8.3.1.2.2.2 GR5): the value is "the algebraic product of the value of its significand and
*> the quantity derived by raising ten to the power of the exponent", so a negative significand gives a negative value (3
*> to 5). A compiler that loses the sign prints 15.0, 30.0 and 5.0.
*>   1  - 0.0E0 = 0        2  +0.0E0 = 0        3  -1.5E1 = -15        4  2 * -1.5E1 = -30
*>   5  -0.5E1 = -5        6  05.0E-1 = 0.5
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9185A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC S9(5)V9(3) VALUE 1.
01 E PIC -(5)9.9.
PROCEDURE DIVISION.
MAIN.
    COMPUTE D = - 0.0E0
    MOVE D TO E
    DISPLAY "1 " E
    COMPUTE D = +0.0E0
    MOVE D TO E
    DISPLAY "2 " E
    COMPUTE D = -1.5E1
    MOVE D TO E
    DISPLAY "3 " E
    COMPUTE D = 2 * -1.5E1
    MOVE D TO E
    DISPLAY "4 " E
    COMPUTE D = -0.5E1
    MOVE D TO E
    DISPLAY "5 " E
    COMPUTE D = 05.0E-1
    MOVE D TO E
    DISPLAY "6 " E
    STOP RUN.
