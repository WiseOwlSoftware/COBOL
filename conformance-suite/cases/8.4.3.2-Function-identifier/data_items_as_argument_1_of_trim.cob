*>--- conformance-case
*> id: data_items_as_argument_1_of_trim
*> rules: [SR-8.4.3.2.3-8, 2014-SR-8.4.2.2.2-8, AR-15.96.3-1,
*>    2014-AR-15.89.2-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of trim-literal-argument-1 and the other tests that name
*> it: each function has an argument of the number, class, category and
*> type that its definition asks for (§2023:8.4.3.2.3 SR8). The flagged
*> tests replace the argument in one statement each.
IDENTIFICATION DIVISION.
PROGRAM-ID. DATAITEM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE " A ".
01 N3 PIC 9(3) VALUE 123.
01 E PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TRIM (X3) TO E
    DISPLAY "LITERAL " E
    MOVE FUNCTION TRIM (X3) TO E
    DISPLAY "NUMERIC " E
    STOP RUN.
