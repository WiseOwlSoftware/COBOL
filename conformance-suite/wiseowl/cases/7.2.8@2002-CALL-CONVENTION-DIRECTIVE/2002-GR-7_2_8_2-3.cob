*>--- conformance-case
*> id: 2002-GR-7_2_8_2-3
*> rules: [2002-GR-7.2.8.2-3, 2002-GR-8.3.1.1.2.1-p1]
*> source-format: free
*> portable: unverified
*>---
*> §2002:7.2.8.2 GR3: "may also be used by the implementor to determine other details needed to interact with a
*> function, method, or program". §2002:8.3.1.1.2.1 p1: "A call-convention-name identifies an implementor-defined
*> convention for mapping a method-name or a program-name to its externalized name and may identify attributes of the
*> linkage mechanism used to interact with a function, method, or program." WiseOwl COBOL's determination
*> (docs/CONFORMANCE.md 2002-DOC-B.1-49): there are no other details and no call-convention-name; CALL-CONVENTION takes
*> only the word COBOL, and another word is refused, COBOL1911. The row is ruled implementor-only
*> (conformance-suite/implementor-only.json); this test pins the choice.
>>CALL-CONVENTION SUITE-CONVENTION
IDENTIFICATION DIVISION.
PROGRAM-ID. CCNAME.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "X"
    STOP RUN.
