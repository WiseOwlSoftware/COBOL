*>--- conformance-case
*> id: type_national_an_alphanumeric_literal_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-9, 2014-AR-15.3-8, 2002-AR-15.2-8]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of type-national-an-alphanumeric-literal: the marked line
*> holds the nearest legal text. §2023:15.3 (§2014:15.3, §2002:15.2) lists
*> the types of argument; National: "A national group item, a national
*> literal, or an elementary data item of" class or usage national shall be
*> specified. DISPLAY-OF takes that type alone (§2023:15.26.3 AR1), and
*> "ABC" is an alphanumeric literal.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPNATC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION DISPLAY-OF(N"ABC") TO R *> <<
    DISPLAY R
    STOP RUN.
