*>--- conformance-case
*> id: type_boolean_an_alphanumeric_literal_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-3, 2014-AR-15.3-3, 2002-AR-15.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of type-boolean-an-alphanumeric-literal: the marked line
*> holds the nearest legal text. §2023:15.3 (§2014:15.3, §2002:15.2) lists
*> the types of argument; Boolean: "A bit group item, a boolean expression
*> or literal, or an elementary boolean data item shall be specified."
*> INTEGER-OF-BOOLEAN takes that type alone (§2023:15.45.3 AR1), and "101"
*> is an alphanumeric literal.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPBOOC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION INTEGER-OF-BOOLEAN(B"101") *> <<
    DISPLAY E
    STOP RUN.
