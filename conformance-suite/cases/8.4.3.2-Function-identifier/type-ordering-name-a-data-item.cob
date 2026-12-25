*>--- conformance-case
*> id: type-ordering-name-a-data-item
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-12, 2014-AR-15.3-11, 2002-AR-15.2-11]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: type_ordering_name_a_data_item_control
*> requires: [A.3-25, A.4.9]
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8 and §2002:8.4.2.2.2 SR6, a
*> syntax rule: "Specific rules governing the number, class, category, and
*> type of argument-1 are given for intrinsic functions in the definition
*> of that intrinsic function".
*> §2023:15.3 (§2014:15.3, §2002:15.2) lists the types of argument;
*> Ordering-name: "An ordering-name defined in the SPECIAL-NAMES paragraph
*> shall be specified." STANDARD-COMPARE of four arguments has an ordering-
*> name as the third, and X4 is a data item.
*> A value compared with itself is equal in every table.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPORDF.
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
    MOVE FUNCTION STANDARD-COMPARE("a" "a" X4 1) TO R *> <<
    DISPLAY R
    STOP RUN.
