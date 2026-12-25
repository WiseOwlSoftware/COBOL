*>--- conformance-case
*> id: type-alphanumeric-a-numeric-item
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-2, 2014-AR-15.3-2, 2002-AR-15.2-2]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: type_alphanumeric_a_numeric_item_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8 and §2002:8.4.2.2.2 SR6, a
*> syntax rule: "Specific rules governing the number, class, category, and
*> type of argument-1 are given for intrinsic functions in the definition
*> of that intrinsic function".
*> §2023:15.3 (§2014:15.3, §2002:15.2) lists the types of argument;
*> Alphanumeric: "A data item of the class alphabetic or alphanumeric or an
*> alphanumeric literal shall be specified." REVERSE takes an argument of
*> class alphabetic, alphanumeric or national (§2023:15.78.3 AR1), and N4
*> is a numeric item.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPANUF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X4 PIC X(4) VALUE "1234".
01 N4 PIC 9(4) VALUE 1234.
01 R PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION REVERSE(N4) TO R *> <<
    DISPLAY R
    STOP RUN.
