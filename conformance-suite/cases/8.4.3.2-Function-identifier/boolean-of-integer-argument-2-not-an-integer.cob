*>--- conformance-case
*> id: boolean-of-integer-argument-2-not-an-integer
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.13.3-2, 2014-AR-15.12.2-2, 2002-AR-15.11.2-2]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: boolean_of_integer_argument_1_not_an_integer_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8 and §2002:8.4.2.2.2 SR6, a
*> syntax rule: "Specific rules governing the number, class, category, and
*> type of argument-1 are given for intrinsic functions in the definition
*> of that intrinsic function".
*> §2023:15.13.3 AR2 (§2014:15.12.2 AR2, §2002:15.11.2 AR2) is such a rule:
*> "Argument-2 shall be a positive nonzero integer." NV has two decimal
*> places, so it is no integer data item; NI is one.
*> 4 in 4 boolean positions is B"0100".
IDENTIFICATION DIVISION.
PROGRAM-ID. BOIARGBF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NI PIC 9(3) VALUE 4.
01 NV PIC 9(3)V99 VALUE 4.5.
01 B PIC 1(4) USAGE DISPLAY.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION BOOLEAN-OF-INTEGER(NI NV) TO B *> <<
    IF B = B"0100" DISPLAY "FOUR" ELSE DISPLAY "NOT FOUR" END-IF
    STOP RUN.
