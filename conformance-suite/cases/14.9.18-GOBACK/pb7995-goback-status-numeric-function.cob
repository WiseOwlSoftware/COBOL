*>--- conformance-case
*> id: pb7995-goback-status-numeric-function
*> rules: [SR-14.9.18.3-6]
*> source-format: free
*>---
*> "Identifier-2 shall reference an integer data item or a data item with usage display or usage national" (§2023:14.9.18.3 SR6).
*> SQRT is a numeric function, which "shall not be specified where an integer operand is required" (§2023:8.4.3.2.3 SR11).
*> The control is pb7995_goback_status_function_identifier.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7995GN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    GOBACK WITH ERROR STATUS FUNCTION SQRT(16).
END PROGRAM PB7995GN.
