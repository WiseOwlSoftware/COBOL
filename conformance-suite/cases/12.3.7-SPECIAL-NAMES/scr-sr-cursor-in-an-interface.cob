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
*> The one clause of the interface is a CURSOR clause. The marked line breaks a second rule with it: "Data-name-1 shall
*> be described in the working-storage or local-storage section" (§2002:12.2.6.2 SR25, §2014:12.3.6.2 SR29,
*> §2023:12.3.7.3 SR29). An interface definition has no data division, so nothing describes WS-CUR, and every CURSOR
*> clause of an interface breaks both rules. Nothing else in the program is wrong. A compiler that accepts the clause
*> in an interface, with or without its data item, fails.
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
