*>--- conformance-case
*> id: interface-special-names-control
*> rules: [SR-12.3.7.3-3, 2014-SR-12.3.6.2-3, 2002-SR-12.2.6.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.3.7.3 SR3 (§2014:12.3.6.2 SR3 and §2002:12.2.6.2 SR3 the same): "In an interface definition, the ALPHABET clause, the
*> CURRENCY clause, the DECIMAL-POINT clause, and the LOCALE clause are the only permitted clauses."
*> The interface has an ALPHABET clause. The control of the tests of a clause that is not permitted there.
IDENTIFICATION DIVISION.
INTERFACE-ID. S12IFCTI.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET VOW IS "A" "E".
END INTERFACE S12IFCTI.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12IFCT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE S12IFCTI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R USAGE OBJECT REFERENCE S12IFCTI.
PROCEDURE DIVISION.
MAIN-P.
    SET R TO NULL
    DISPLAY "RUN"
    STOP RUN.
END PROGRAM S12IFCT.
