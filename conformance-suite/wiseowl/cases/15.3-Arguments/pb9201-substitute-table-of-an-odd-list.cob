*>--- conformance-case
*> id: pb9201-substitute-table-of-an-odd-list
*> rules: [AR-15.3-p8, FMT-15.87.2]
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-ALL-SUBSCRIPT-ARGUMENTS
*> (docs/conformance/3). 15.3: with ALL as a subscript "the effect is as if
*> each table element associated with that subscript position were specified",
*> so a table of a fixed OCCURS count is checked as the list written out.
*> C has three elements: SUBSTITUTE("x" C(ALL)) is SUBSTITUTE("x" C(1) C(2)
*> C(3)), whose third element has no argument-3.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9201A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T VALUE "abc".
   05 C PIC X OCCURS 3 TIMES.
01 R PIC X(8).
PROCEDURE DIVISION.
MAIN-1.
    MOVE FUNCTION SUBSTITUTE("x" C(ALL)) TO R
    DISPLAY R
    STOP RUN.
