*>--- conformance-case
*> id: g2002-defined-condition-reserved-word
*> rules: [2002-SR-7.2.7.3.2-1]
*> flag: {kind: syntax, at: [2002]}
*> control: g2002-defined-condition-reserved-word-control
*> source-format: free
*>---
*> §2002:7.2.7.3.2 SR1 - "Compilation-variable-name-1 shall not be the same as a compiler-directive
*> reserved word": PROPAGATE is a compiler-directive reserved word.
IDENTIFICATION DIVISION.
PROGRAM-ID. DFCRSVB.
PROCEDURE DIVISION.
MAIN-P.
>>IF PROPAGATE IS NOT DEFINED *> <<
    DISPLAY "OK"
>>END-IF
    STOP RUN.
