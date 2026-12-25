*>--- conformance-case
*> id: g2002-define-reserved-word
*> rules: [2002-SR-7.2.9.2-1]
*> flag: {kind: syntax, at: [2002]}
*> control: g2002-define-reserved-word-control
*> source-format: free
*>---
*> §2002:7.2.9.2 SR1 - "Compilation-variable-name-1 shall not be the same as a compiler-directive
*> reserved word": PROPAGATE is a compiler-directive reserved word.
IDENTIFICATION DIVISION.
PROGRAM-ID. DFNRSVB.
PROCEDURE DIVISION.
MAIN-P.
>>DEFINE PROPAGATE AS 1 *> <<
    DISPLAY "OK"
    STOP RUN.
