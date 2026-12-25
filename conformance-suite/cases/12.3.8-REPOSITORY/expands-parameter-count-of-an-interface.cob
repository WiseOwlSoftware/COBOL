*>--- conformance-case
*> id: expands-parameter-count-of-an-interface
*> rules: [GR-12.3.8.4-8, 2014-GR-12.3.7.3-8, 2002-GR-12.2.7.3-8]
*> flag: {kind: syntax, at: {from: 2002}, why: "The rule counts the parameters two places of the source text write"}
*> control: expands-parameter-count-of-an-interface-control
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:12.3.8.4 GR8 (§2014:12.3.7.3 GR8 and §2002:12.2.7.3 GR8 the same): "The number of parameters in the USING phrase of
*> the EXPANDS phrase of the interface-specifier shall be the same as the number of parameters in the USING phrase of the
*> INTERFACE-ID paragraph of interface-name-3."
*> EPCIG has one parameter and the specifier gives two. The control gives one.
IDENTIFICATION DIVISION.
CLASS-ID. EPCIBX.
END CLASS EPCIBX.
IDENTIFICATION DIVISION.
INTERFACE-ID. EPCIG USING EL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS EL.
END INTERFACE EPCIG.
IDENTIFICATION DIVISION.
PROGRAM-ID. EPCIM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS EPCIBX
    INTERFACE EPCIG
    INTERFACE EPCIGX EXPANDS EPCIG USING EPCIBX EPCIBX. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "MAIN"
    STOP RUN.
END PROGRAM EPCIM.
