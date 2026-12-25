*>--- conformance-case
*> id: type_integer_a_literal_with_a_fraction_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-6, 2014-AR-15.3-5, 2002-AR-15.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of type-integer-a-literal-with-a-fraction: the marked line
*> holds the nearest legal text. §2023:15.3 (§2014:15.3, §2002:15.2) lists
*> the types of argument; Integer: "An arithmetic expression that will
*> always result in an integer value or an integer data item shall be
*> specified." FACTORIAL takes an integer (§2023:15.36.3 AR1), and 3.5 is
*> none.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPINTC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION FACTORIAL(3) *> <<
    DISPLAY E
    STOP RUN.
