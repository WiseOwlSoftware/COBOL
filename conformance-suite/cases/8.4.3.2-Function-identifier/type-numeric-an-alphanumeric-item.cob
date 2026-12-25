*>--- conformance-case
*> id: type-numeric-an-alphanumeric-item
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-10, 2014-AR-15.3-9, 2002-AR-15.2-9]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: type_numeric_an_alphanumeric_item_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8 and §2002:8.4.2.2.2 SR6, a
*> syntax rule: "Specific rules governing the number, class, category, and
*> type of argument-1 are given for intrinsic functions in the definition
*> of that intrinsic function".
*> §2023:15.3 (§2014:15.3, §2002:15.2) lists the types of argument;
*> Numeric: "An arithmetic expression or a numeric data item shall be
*> specified." SQRT takes that type alone (§2023:15.84.3 AR1), and X4 is an
*> alphanumeric item, though it holds digits.
*> The square root of 16 is 4.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPNUMF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X4 PIC X(4) VALUE "0016".
01 N4 PIC 9(4) VALUE 16.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION SQRT(X4) *> <<
    DISPLAY E
    STOP RUN.
