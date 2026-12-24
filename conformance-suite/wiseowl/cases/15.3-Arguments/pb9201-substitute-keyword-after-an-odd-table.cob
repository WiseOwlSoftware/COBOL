*>--- conformance-case
*> id: pb9201-substitute-keyword-after-an-odd-table
*> rules: [AR-15.3-p8, FMT-15.87.2]
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-ALL-SUBSCRIPT-ARGUMENTS
*> (docs/conformance/3). 15.3: with ALL as a subscript "the effect is as if
*> each table element associated with that subscript position were specified",
*> so a table of a fixed OCCURS count is checked as the list written out.
*> FIRST stands after C(1), C(2) and C(3): between an argument-2 and its
*> argument-3.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9201B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T VALUE "abc".
   05 C PIC X OCCURS 3 TIMES.
01 R PIC X(8).
PROCEDURE DIVISION.
MAIN-1.
    MOVE FUNCTION SUBSTITUTE("x" C(ALL) FIRST "a" "b") TO R
    DISPLAY R
    STOP RUN.
