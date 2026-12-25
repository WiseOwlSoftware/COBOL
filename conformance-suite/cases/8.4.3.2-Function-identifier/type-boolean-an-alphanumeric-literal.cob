*>--- conformance-case
*> id: type-boolean-an-alphanumeric-literal
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-3, 2014-AR-15.3-3, 2002-AR-15.2-3]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: type_boolean_an_alphanumeric_literal_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8 and §2002:8.4.2.2.2 SR6, a
*> syntax rule: "Specific rules governing the number, class, category, and
*> type of argument-1 are given for intrinsic functions in the definition
*> of that intrinsic function".
*> §2023:15.3 (§2014:15.3, §2002:15.2) lists the types of argument;
*> Boolean: "A bit group item, a boolean expression or literal, or an
*> elementary boolean data item shall be specified." INTEGER-OF-BOOLEAN
*> takes that type alone (§2023:15.45.3 AR1), and "101" is an alphanumeric
*> literal.
*> B"101" is 5.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPBOOF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION INTEGER-OF-BOOLEAN("101") *> <<
    DISPLAY E
    STOP RUN.
