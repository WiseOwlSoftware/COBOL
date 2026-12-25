*>--- conformance-case
*> id: constant-expression-later-operand-data-name
*> rules: [SR-13.10.3-7, 2014-SR-13.10.2-7, 2002-SR-13.9.2-7]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: constant-expression-later-operand-ok
*> source-format: free
*>---
*> §2023:13.10.3 SR7 (§2014:13.10.2 SR7, §2002:13.9.2 SR7): "all of the operands shall be literals and none shall be
*> compilation-variable-names". The second operand is the data-name D.
*> Fails if only the leading operand is looked at.
>>DEFINE CV1 AS 3
IDENTIFICATION DIVISION.
PROGRAM-ID. P31COD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC 9 VALUE 3.
01 K CONSTANT AS 1 + D. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
