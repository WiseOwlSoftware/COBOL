*>--- conformance-case
*> id: separators_are_not_the_value
*> rules: [GR-8.3.3.2.4-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.3.3.2.4 GR1: "The separators that delimit the alphanumeric literal are not included in the value of the alphanumeric
*> literal." The lengths and the texts of literals in either quotation symbol, with the other one inside, with a doubled one
*> inside, with a hexadecimal separator and with nothing inside.
*> Fails if a separator is counted or shown.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8SEP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(6).
01 L PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "[" "ABC" "|" 'ABC' "|" "A'C" "|" 'A"C' "|" "A""C" "|" 'A''C' "]"
    MOVE FUNCTION LENGTH("ABC") TO L
    DISPLAY L
    MOVE FUNCTION LENGTH('ABC') TO L
    DISPLAY L
    MOVE FUNCTION LENGTH("A""C") TO L
    DISPLAY L
    MOVE FUNCTION LENGTH("") TO L
    DISPLAY L
    MOVE FUNCTION LENGTH(X"") TO L
    DISPLAY L
    MOVE "ABC" TO X
    IF X(1:1) = "A" AND X(3:1) = "C" AND X(4:3) = SPACES DISPLAY "MOVED" ELSE DISPLAY "MOVED WITH A SEPARATOR" END-IF
    STOP RUN.
