*>--- conformance-case
*> id: pb9185-negative-zero-literal-in-compute
*> rules: [SR-8.3.3.3.3-4, 2014-SR-8.3.1.2.2.2-4,
*>    2002-SR-8.3.1.2.2.2-4]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb9185-negative-zero-literal-in-compute-control
*>---
*> §2023:8.3.3.3.3 SR4 (§2014:8.3.1.2.2.2 SR4, §2002:8.3.1.2.2.2 SR4): when all the digits of the significand are zero,
*> neither the significand nor the exponent shall have a negative sign. -0.0E0 is one literal here, the whole expression: a unary operator
*> is followed by a space (§2023:8.7.1), and none follows the sign. pb9185_signed_floating_literals_in_expressions is the
*> legal side.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9185B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC S9(5)V9(3) VALUE 1.
PROCEDURE DIVISION.
MAIN.
    COMPUTE D = -0.0E0  *> <<
    STOP RUN.
