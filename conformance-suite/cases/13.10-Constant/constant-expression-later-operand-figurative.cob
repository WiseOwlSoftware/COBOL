*>--- conformance-case
*> id: constant-expression-later-operand-figurative
*> rules: [SR-13.10.3-6, 2014-SR-13.10.2-6, 2002-SR-13.9.2-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: constant-expression-later-operand-ok
*> source-format: free
*>---
*> §2023:13.10.3 SR6 (§2014:13.10.2 SR6, §2002:13.9.2 SR6): "Neither literal-1 nor any of the literals in
*> arithmetic-expression-1 shall be a figurative constant." The second operand is one.
*> Fails if only the leading operand is looked at.
>>DEFINE CV1 AS 3
IDENTIFICATION DIVISION.
PROGRAM-ID. P31COF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC 9 VALUE 3.
01 K CONSTANT AS 1 + ZERO. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
