*>--- conformance-case
*> id: annuity_argument_2_not_an_integer_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.9.3-3, 2014-AR-15.9.2-3, 2002-AR-15.8.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of annuity-argument-2-not-an-integer: the marked line holds
*> the nearest legal text. §2023:15.9.3 AR3 (§2014:15.9.2 AR3, §2002:15.8.2
*> AR3) is such a rule: "Argument-2 shall be a positive integer." NV has
*> two decimal places, so it is no integer data item; NI is one.
IDENTIFICATION DIVISION.
PROGRAM-ID. ANNINTC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NI PIC 9(3) VALUE 2.
01 NV PIC 9(3)V99 VALUE 2.5.
01 E PIC 9.9(4).
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E ROUNDED = FUNCTION ANNUITY(1 NI) *> <<
    DISPLAY E
    STOP RUN.
