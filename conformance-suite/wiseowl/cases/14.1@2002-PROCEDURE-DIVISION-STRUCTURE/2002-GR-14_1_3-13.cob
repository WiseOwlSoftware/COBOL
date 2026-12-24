*>--- conformance-case
*> id: 2002-GR-14_1_3-13
*> rules: [GR-14.2.3-13, 2002-GR-14.1.3-13, 2002-GR-14.5.1-p5, 2014-GR-14.6.1-p5]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.1.3 GR13: "the implementor shall specify the restrictions and mechanisms for all supported language
*> products". §2002:14.5.1 p5: "the requirements for the relationship and interaction between the COBOL and the
*> non-COBOL modules are defined by the implementor" (§2014:14.6.1 p5 likewise). WiseOwl COBOL's determination (docs/CONFORMANCE.md
*> 2002-DOC-B.1-108): a .NET language is supported, and only as the activating element; no element of another language
*> can be activated. A CALL resolves only a COBOL program: with checking on, the CALL of a name no COBOL program has
*> raises EC-PROGRAM-NOT-FOUND, and the run unit goes on. The rows of the run unit are ruled implementor-only
*> (conformance-suite/implementor-only.json); this test pins the choice.
*> §2023:14.2.3 GR13 has the same words.
>>TURN EC-PROGRAM CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. FOREIGN.
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SUITE-FOREIGN-ELEMENT"
        ON EXCEPTION DISPLAY "NOT ACTIVATED " FUNCTION EXCEPTION-STATUS
        NOT ON EXCEPTION DISPLAY "ACTIVATED"
    END-CALL
    DISPLAY "GOES ON"
    STOP RUN.
