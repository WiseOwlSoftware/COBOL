*>--- conformance-case
*> id: pb3429-constant-qualified-operand-ok
*> rules: [SR-7.3.6.2-1, 2002-SR-13.9.2-7, 2014-SR-13.10.2-7,
*>    SR-13.10.3-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb3429-constant-qualified-operand:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3429N01-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X.
   05 FOO PIC 9.
01 C CONSTANT AS 1 + 1.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
