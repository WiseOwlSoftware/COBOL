*>--- conformance-case
*> id: pb9201-substitute-national-table-of-an-odd-list
*> rules: [AR-15.3-p8, FMT-15.87.2]
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-ALL-SUBSCRIPT-ARGUMENTS
*> (docs/conformance/3). 15.3: with ALL as a subscript "the effect is as if
*> each table element associated with that subscript position were specified",
*> so a table of a fixed OCCURS count is checked as the list written out.
*> The list is refused whatever the class of its arguments: here national.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9201C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 C PIC N USAGE NATIONAL OCCURS 3 TIMES VALUE N"a".
01 R PIC N(8) USAGE NATIONAL.
PROCEDURE DIVISION.
MAIN-1.
    MOVE FUNCTION SUBSTITUTE(N"x" C(ALL)) TO R
    DISPLAY R
    STOP RUN.
