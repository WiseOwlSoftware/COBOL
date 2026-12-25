*>--- conformance-case
*> id: constant-dup-expression-differs
*> rules: [SR-13.10.3-9, 2014-SR-13.10.2-9, 2002-SR-13.9.2-9]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: constant-dup-expression-differs-ok
*> source-format: free
*>---
*> §2023:13.10.3 SR9 (§2014:13.10.2 SR9, §2002:13.9.2 SR9): "If constant-name-1 duplicates another constant-name, the
*> specification of arithmetic-expression-1" and the other operands "shall be the same as specified in the other
*> constant-name." The two expressions differ in their text and in their value.
*> Fails if any two arithmetic expressions are taken as the same.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31CD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 2 + 3.
01 K CONSTANT AS 2 * 4. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
