*>--- conformance-case
*> id: pb7995-stop-status-numeric-function
*> rules: [SR-14.9.42.3-2, 2002-SR-14.8.38.2-2, 2014-SR-14.9.38.2-2]
*> source-format: free
*>---
*> "Identifier-1 shall reference an integer data item or a data item with usage display or usage national" (§2023:14.9.42.3 SR2).
*> SQRT is a numeric function: it has no usage (§2023:15.2) and "A numeric function shall not be specified where an integer
*> operand is required, even though a particular reference of the numeric function might yield an integer value."
*> (§2023:8.4.3.2.3 SR11). The control is pb7995_stop_status_function_identifier.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7995NF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN WITH ERROR STATUS FUNCTION SQRT(16).
END PROGRAM PB7995NF.
