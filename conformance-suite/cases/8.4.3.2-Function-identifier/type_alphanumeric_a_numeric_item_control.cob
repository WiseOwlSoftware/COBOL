*>--- conformance-case
*> id: type_alphanumeric_a_numeric_item_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-2, 2014-AR-15.3-2, 2002-AR-15.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of type-alphanumeric-a-numeric-item: the marked line holds
*> the nearest legal text. §2023:15.3 (§2014:15.3, §2002:15.2) lists the
*> types of argument; Alphanumeric: "A data item of the class alphabetic or
*> alphanumeric or an alphanumeric literal shall be specified." REVERSE
*> takes an argument of class alphabetic, alphanumeric or national
*> (§2023:15.78.3 AR1), and N4 is a numeric item.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPANUC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X4 PIC X(4) VALUE "1234".
01 N4 PIC 9(4) VALUE 1234.
01 R PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION REVERSE(X4) TO R *> <<
    DISPLAY R
    STOP RUN.
