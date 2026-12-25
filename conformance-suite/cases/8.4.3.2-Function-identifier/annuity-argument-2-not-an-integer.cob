*>--- conformance-case
*> id: annuity-argument-2-not-an-integer
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.9.3-3, 2014-AR-15.9.2-3, 2002-AR-15.8.2-3]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: annuity_argument_2_not_an_integer_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8 and §2002:8.4.2.2.2 SR6, a
*> syntax rule: "Specific rules governing the number, class, category, and
*> type of argument-1 are given for intrinsic functions in the definition
*> of that intrinsic function".
*> §2023:15.9.3 AR3 (§2014:15.9.2 AR3, §2002:15.8.2 AR3) is such a rule:
*> "Argument-2 shall be a positive integer." NV has two decimal places, so
*> it is no integer data item; NI is one.
*> ANNUITY(1 2) = 1 / (1 - 1/4) = 1.3333.
IDENTIFICATION DIVISION.
PROGRAM-ID. ANNINTF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NI PIC 9(3) VALUE 2.
01 NV PIC 9(3)V99 VALUE 2.5.
01 E PIC 9.9(4).
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E ROUNDED = FUNCTION ANNUITY(1 NV) *> <<
    DISPLAY E
    STOP RUN.
