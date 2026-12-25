*>--- conformance-case
*> id: numeric_extreme_class_conditions
*> rules: [SR-8.8.4.4.3-6, GR-8.8.4.4.4-2, GR-8.8.4.4.4-3,
*>    2014-SR-8.8.4.1.3.2-6, 2014-GR-8.8.4.1.3.3-2,
*>    2014-GR-8.8.4.1.3.3-3, FMT-8.8.4.4.2, 2014-FMT-8.8.4.1.3.1]
*> accept: {from: 2014}
*> requires: [A.3-3]
*> source-format: free
*>---
*> §2014:8.8.4.1.3.2 SR6: "If FARTHEST-FROM-ZERO, IN-ARITHMETIC-RANGE, or NEAREST-TO-ZERO is specified, identifier-1 shall
*> reference a data item whose category is numeric." S and U are of that category, and the picture alone fixes their
*> extremes: S9(3)V99 holds values from -999.99 through 999.99, the nonzero ones nearest to zero are -.01 and .01; 9(2) holds
*> 0 through 99.
*> §2014:8.8.4.1.3.3 GR3: FARTHEST-FROM-ZERO is true for "the numeric value farthest from zero that may be contained in
*> that data item, whether that value is positive or negative"; NEAREST-TO-ZERO for "the nonzero numeric value nearest to
*> zero". IN-ARITHMETIC-RANGE is judged against the intermediate data item of standard-decimal arithmetic, whose range holds
*> every value of these pictures. Each line shows FAR, NEAR and RANGE as Y or N.
IDENTIFICATION DIVISION.
PROGRAM-ID. NUMEXTR.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC S9(3)V99.
01 U PIC 9(2).
01 A PIC X(3).
PROCEDURE DIVISION.
M1.
    MOVE 999.99 TO S
    PERFORM SHOW-S
    DISPLAY "999.99 " A
    MOVE -999.99 TO S
    PERFORM SHOW-S
    DISPLAY "-999.99 " A
    MOVE 999.98 TO S
    PERFORM SHOW-S
    DISPLAY "999.98 " A
    MOVE .01 TO S
    PERFORM SHOW-S
    DISPLAY ".01 " A
    MOVE -.01 TO S
    PERFORM SHOW-S
    DISPLAY "-.01 " A
    MOVE .02 TO S
    PERFORM SHOW-S
    DISPLAY ".02 " A
    MOVE 99 TO U
    IF U IS FARTHEST-FROM-ZERO AND U IS NOT NEAREST-TO-ZERO
        DISPLAY "99 FARTHEST"
    ELSE
        DISPLAY "99 OTHER"
    END-IF
    MOVE 1 TO U
    IF U IS NEAREST-TO-ZERO AND U IS NOT FARTHEST-FROM-ZERO
        DISPLAY "1 NEAREST"
    ELSE
        DISPLAY "1 OTHER"
    END-IF
    MOVE 0 TO U
    IF U IS NEAREST-TO-ZERO
        DISPLAY "0 NEAREST"
    ELSE
        DISPLAY "0 NOT NEAREST"
    END-IF
    STOP RUN.
SHOW-S.
    MOVE "NNN" TO A
    IF S IS FARTHEST-FROM-ZERO MOVE "Y" TO A (1:1) END-IF
    IF S IS NEAREST-TO-ZERO MOVE "Y" TO A (2:1) END-IF
    IF S IS IN-ARITHMETIC-RANGE MOVE "Y" TO A (3:1) END-IF.
