*>--- conformance-case
*> id: boolean_of_integer_argument_1_not_an_integer_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.13.3-1, 2014-AR-15.12.2-1, 2002-AR-15.11.2-1, AR-15.13.3-2,
*>    2014-AR-15.12.2-2, 2002-AR-15.11.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of boolean-of-integer-argument-1-not-an-integer: the marked
*> line holds the nearest legal text. §2023:15.13.3 AR1 (§2014:15.12.2 AR1,
*> §2002:15.11.2 AR1) is such a rule: "Argument-1 shall be a positive
*> integer." NV has two decimal places, so it is no integer data item; NI
*> is one.
IDENTIFICATION DIVISION.
PROGRAM-ID. BOIARGAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NI PIC 9(3) VALUE 4.
01 NV PIC 9(3)V99 VALUE 4.5.
01 B PIC 1(4) USAGE DISPLAY.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION BOOLEAN-OF-INTEGER(NI NI) TO B *> <<
    IF B = B"0100" DISPLAY "FOUR" ELSE DISPLAY "NOT FOUR" END-IF
    STOP RUN.
