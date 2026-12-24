*>--- conformance-case
*> id: pb9201-trim-table-argument-2-of-two-characters
*> rules: [AR-15.3-p8, AR-15.96.3-2]
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-ALL-SUBSCRIPT-ARGUMENTS
*> (docs/conformance/3). 15.3: with ALL as a subscript "the effect is as if
*> each table element associated with that subscript position were specified",
*> so a table of a fixed OCCURS count is checked as the list written out.
*> TRIM(V(ALL)) is TRIM(V(1) V(2) V(3)): V(2) and V(3) stand for argument-2,
*> which has one character (15.96.3 AR2), and an element has two.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9201D.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T VALUE "aabbcc".
   05 V PIC XX OCCURS 3 TIMES.
01 R PIC X(8).
PROCEDURE DIVISION.
MAIN-1.
    MOVE FUNCTION TRIM(V(ALL)) TO R
    DISPLAY R
    STOP RUN.
