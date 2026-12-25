*>--- conformance-case
*> id: constant-dup-expression-differs-ok
*> rules: [SR-13.10.3-9, 2014-SR-13.10.2-9, 2002-SR-13.9.2-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of constant-dup-expression-differs: the second entry has the expression of the first.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31CDK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 2 + 3.
01 K CONSTANT AS 2 + 3.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
