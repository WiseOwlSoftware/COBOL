*>--- conformance-case
*> id: interface-order-table-alone
*> rules: [SR-12.3.7.3-3, 2014-SR-12.3.6.2-3, 2002-SR-12.2.6.2-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: interface-special-names-control
*> requires: [A.3-25, A.4.9]
*> source-format: free
*>---
*> §2023:12.3.7.3 SR3 (§2014:12.3.6.2 SR3 and §2002:12.2.6.2 SR3 the same): "In an interface definition, the ALPHABET clause, the
*> CURRENCY clause, the DECIMAL-POINT clause, and the LOCALE clause are the only permitted clauses."
*> The one clause of the interface is an ORDER TABLE clause.
IDENTIFICATION DIVISION.
INTERFACE-ID. S12IFOTI.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ORDER TABLE OT IS SUITE-ORDER-TABLE. *> <<
END INTERFACE S12IFOTI.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12IFOT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE S12IFOTI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R USAGE OBJECT REFERENCE S12IFOTI.
PROCEDURE DIVISION.
MAIN-P.
    SET R TO NULL
    DISPLAY "RUN"
    STOP RUN.
END PROGRAM S12IFOT.
