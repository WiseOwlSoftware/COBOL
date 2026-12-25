*>--- conformance-case
*> id: type-integer-a-literal-with-a-fraction
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-6, 2014-AR-15.3-5, 2002-AR-15.2-5, 2002-AR-15.31.2-1, 2014-AR-15.33.2-1,
*>    AR-15.36.3-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: type_integer_a_literal_with_a_fraction_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8 and §2002:8.4.2.2.2 SR6, a
*> syntax rule: "Specific rules governing the number, class, category, and
*> type of argument-1 are given for intrinsic functions in the definition
*> of that intrinsic function".
*> §2023:15.3 (§2014:15.3, §2002:15.2) lists the types of argument;
*> Integer: "An arithmetic expression that will always result in an integer
*> value or an integer data item shall be specified." FACTORIAL takes an
*> integer (§2023:15.36.3 AR1), and 3.5 is none.
*> 3! = 6.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPINTF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION FACTORIAL(3.5) *> <<
    DISPLAY E
    STOP RUN.
