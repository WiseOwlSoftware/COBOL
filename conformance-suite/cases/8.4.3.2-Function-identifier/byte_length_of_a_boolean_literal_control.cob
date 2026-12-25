*>--- conformance-case
*> id: byte_length_of_a_boolean_literal_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.14.3-1, 2014-AR-15.13.2-1, 2002-AR-15.12.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of byte-length-of-a-boolean-literal: the marked line holds
*> the nearest legal text. §2023:15.14.3 AR1 (§2014:15.13.2 AR1,
*> §2002:15.12.2 AR1) is such a rule: "Argument-1 shall be an alphanumeric
*> or national literal", or a based entry, a type-name or a data item. A
*> boolean literal is none of these, and LENGTH, whose rule lists it, is
*> another function.
IDENTIFICATION DIVISION.
PROGRAM-ID. BYLBOOC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION BYTE-LENGTH("101") TO E *> <<
    DISPLAY E
    STOP RUN.
