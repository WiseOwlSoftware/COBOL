*>--- conformance-case
*> id: type_locale_name_a_data_item_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-8, 2014-AR-15.3-7, 2002-AR-15.2-7]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> The control of type-locale-name-a-data-item: the marked line holds the
*> nearest legal text. §2023:15.3 (§2014:15.3, §2002:15.2) lists the types
*> of argument; Locale-name: "A locale-name defined in the SPECIAL-NAMES
*> paragraph shall be specified." The third argument of LOCALE-COMPARE is a
*> locale-name (§2023:15.51.2), and X4 is a data item.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPLOCC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X4 PIC X(4) VALUE "L1".
01 R PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LOCALE-COMPARE("a" "a" L1) TO R *> <<
    DISPLAY R
    STOP RUN.
