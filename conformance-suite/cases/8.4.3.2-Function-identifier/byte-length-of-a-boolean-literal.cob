*>--- conformance-case
*> id: byte-length-of-a-boolean-literal
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.14.3-1, 2014-AR-15.13.2-1, 2002-AR-15.12.2-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: byte_length_of_a_boolean_literal_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8 and §2002:8.4.2.2.2 SR6, a
*> syntax rule: "Specific rules governing the number, class, category, and
*> type of argument-1 are given for intrinsic functions in the definition
*> of that intrinsic function".
*> §2023:15.14.3 AR1 (§2014:15.13.2 AR1, §2002:15.12.2 AR1) is such a rule:
*> "Argument-1 shall be an alphanumeric or national literal", or a based
*> entry, a type-name or a data item. A boolean literal is none of these,
*> and LENGTH, whose rule lists it, is another function.
IDENTIFICATION DIVISION.
PROGRAM-ID. BYLBOOF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION BYTE-LENGTH(B"101") TO E *> <<
    DISPLAY E
    STOP RUN.
