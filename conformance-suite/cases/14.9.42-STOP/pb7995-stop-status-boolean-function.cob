*>--- conformance-case
*> id: pb7995-stop-status-boolean-function
*> rules: [SR-14.9.42.3-2, 2002-SR-14.8.38.2-2, 2014-SR-14.9.38.2-2]
*> source-format: free
*>---
*> "Identifier-1 shall reference an integer data item or a data item with usage display or usage national" (§2023:14.9.42.3 SR2).
*> A boolean function has an implicit usage bit (§2023:15.2), so its value is none of the three.
*> The control is pb7995_stop_status_function_identifier.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7995BF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN WITH ERROR STATUS FUNCTION BOOLEAN-OF-INTEGER(7, 4).
END PROGRAM PB7995BF.
