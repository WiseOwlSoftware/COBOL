*>--- conformance-case
*> id: type_ordering_name_a_data_item_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-12, 2014-AR-15.3-11, 2002-AR-15.2-11]
*> accept: {from: 2002}
*> requires: [A.3-25, A.4.9]
*> source-format: free
*>---
*> The control of type-ordering-name-a-data-item: the marked line holds the
*> nearest legal text. §2023:15.3 (§2014:15.3, §2002:15.2) lists the types
*> of argument; Ordering-name: "An ordering-name defined in the SPECIAL-
*> NAMES paragraph shall be specified." STANDARD-COMPARE of four arguments
*> has an ordering-name as the third, and X4 is a data item.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPORDC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ORDER TABLE OT IS SUITE-ORDER-TABLE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X4 PIC X(4) VALUE "OT".
01 R PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION STANDARD-COMPARE("a" "a" OT 1) TO R *> <<
    DISPLAY R
    STOP RUN.
