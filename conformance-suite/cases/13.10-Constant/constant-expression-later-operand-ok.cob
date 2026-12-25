*>--- conformance-case
*> id: constant-expression-later-operand-ok
*> rules: [SR-13.10.3-6, 2014-SR-13.10.2-6, 2002-SR-13.9.2-6,
*>    SR-13.10.3-7, 2014-SR-13.10.2-7, 2002-SR-13.9.2-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of constant-expression-later-operand-figurative, constant-expression-later-operand-data-name and
*> constant-expression-later-operand-compilation-variable: every operand is a numeric literal.
>>DEFINE CV1 AS 3
IDENTIFICATION DIVISION.
PROGRAM-ID. P31COK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC 9 VALUE 3.
01 K CONSTANT AS 1 + 3.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
