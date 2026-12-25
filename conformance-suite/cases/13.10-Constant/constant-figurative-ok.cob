*>--- conformance-case
*> id: constant-figurative-ok
*> rules: [2002-SR-13.9.2-6, 2014-SR-13.10.2-6, SR-13.10.3-6,
*>    2014-SR-8.3.1.2.5.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of constant-figurative:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGKC05-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS "A".
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
