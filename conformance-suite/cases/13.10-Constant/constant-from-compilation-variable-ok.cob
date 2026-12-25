*>--- conformance-case
*> id: constant-from-compilation-variable-ok
*> rules: [2002-SR-13.9.2-8, 2014-SR-13.10.2-8, SR-13.10.3-8,
*>    SR-8.4.6.9-p1, 2002-SR-8.4.5.8-p1, 2014-SR-8.4.5.8-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of constant-from-compilation-variable:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGKC09-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
>>DEFINE MYVAR AS 5
01 K CONSTANT FROM MYVAR.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
