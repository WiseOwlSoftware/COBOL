*>--- conformance-case
*> id: scr-sr-cursor-in-an-interface
*> rules: [SR-12.3.7.3-3, 2014-SR-12.3.6.2-3, 2002-SR-12.2.6.2-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: interface-special-names-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2023:12.3.7.3 SR3 (§2014:12.3.6.2 SR3 and §2002:12.2.6.2 SR3 the same): "In an interface definition, the ALPHABET
*> clause, the CURRENCY clause, the DECIMAL-POINT clause, and the LOCALE clause are the only permitted clauses."
*> The one clause of the interface is a CURSOR clause, and that clause is what makes the program wrong: an interface
*> definition has no data division, so the data item it names cannot be described there. A compiler that accepts it, or
*> that takes the clauses of a program in an interface, fails.
IDENTIFICATION DIVISION.
INTERFACE-ID. SRPIFCUI.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR. *> <<
END INTERFACE SRPIFCUI.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPIFCU.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE SRPIFCUI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R USAGE OBJECT REFERENCE SRPIFCUI.
PROCEDURE DIVISION.
MAIN-P.
    SET R TO NULL
    DISPLAY "RUN"
    STOP RUN.
END PROGRAM SRPIFCU.
