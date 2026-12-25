*>--- conformance-case
*> id: g2002-directive-without-instruction
*> rules: [SR-7.3.3-5, 2014-SR-7.3.2-5, 2002-SR-7.2.2-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: g2002-directive-without-instruction-control
*> source-format: free
*>---
*> §2023:7.3.3 SR5 - "A compiler directive is composed of the compiler directive indicator,
*> optionally followed by the COBOL character space, followed by compiler-instruction": no
*> compiler-instruction follows the indicator.
IDENTIFICATION DIVISION.
PROGRAM-ID. DIRNOINB.
PROCEDURE DIVISION.
MAIN-P.
>> *> <<
    DISPLAY "OK"
    STOP RUN.
