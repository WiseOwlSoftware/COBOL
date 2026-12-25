*>--- conformance-case
*> id: type_numeric_an_alphanumeric_item_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-10, 2014-AR-15.3-9, 2002-AR-15.2-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of type-numeric-an-alphanumeric-item: the marked line holds
*> the nearest legal text. §2023:15.3 (§2014:15.3, §2002:15.2) lists the
*> types of argument; Numeric: "An arithmetic expression or a numeric data
*> item shall be specified." SQRT takes that type alone (§2023:15.84.3
*> AR1), and X4 is an alphanumeric item, though it holds digits.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPNUMC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X4 PIC X(4) VALUE "0016".
01 N4 PIC 9(4) VALUE 16.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION SQRT(N4) *> <<
    DISPLAY E
    STOP RUN.
