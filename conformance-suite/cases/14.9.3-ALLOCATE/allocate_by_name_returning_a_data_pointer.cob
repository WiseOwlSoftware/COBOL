*>--- conformance-case
*> id: allocate_by_name_returning_a_data_pointer
*> rules: [2002-SR-14.8.3.2-3, 2014-SR-14.9.3.2-3, SR-14.9.3.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.3.3 SR3 (§2014:14.9.3.2, §2002:14.8.3.2): "Data-name-2 shall reference a data item of category data-pointer." L1DP
*> is one, and both it and the address of L1B are set to the address of the storage (GR4). The control of
*> l1-allocate-returning-program-pointer. Fails if the data-pointer is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALCBNDP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L1B PIC X(5) BASED.
01 L1DP USAGE POINTER.
PROCEDURE DIVISION.
MAIN-P.
    ALLOCATE L1B RETURNING L1DP.
    IF L1DP = ADDRESS OF L1B DISPLAY "SAME" ELSE DISPLAY "ANOTHER" END-IF.
    STOP RUN.
