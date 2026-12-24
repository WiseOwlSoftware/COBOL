*>--- conformance-case
*> id: pb9201_table_all_as_written_out
*> rules: [AR-15.3-p8, RV-15.87.4-3, RV-15.96.4-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> WiseOwl COBOL's determination D-ALL-SUBSCRIPT-ARGUMENTS
*> (docs/conformance/3). 15.3: with ALL as a subscript "the effect is as if
*> each table element associated with that subscript position were specified",
*> so a table of a fixed OCCURS count is checked as the list written out.
*> The legal lists are accepted, each beside the same list written out: an odd
*> table completed by the argument after it, a keyword before a table, a table
*> that is a whole list, and TRIM whose argument-2s are the elements of a
*> table. The table of an OCCURS DEPENDING ON has its count at run time: with
*> three elements SUBSTITUTE("x" D(ALL)) has an argument-2 without an
*> argument-3, EC-ARGUMENT-FUNCTION is raised and the receiver keeps its
*> content; with two it is a pair.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9201E.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T VALUE "abc".
   05 C PIC X OCCURS 3 TIMES.
01 B PIC X(5) VALUE "bcxcb".
01 M PIC 9 VALUE 3.
01 U.
   05 D PIC X OCCURS 1 TO 3 TIMES DEPENDING ON M.
01 R PIC X(8).
PROCEDURE DIVISION.
DECLARATIVES.
FN SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
FN-1.
    DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-1.
    MOVE "xyx" TO U.
    MOVE FUNCTION SUBSTITUTE("abcabc" C(ALL) "z") TO R.
    DISPLAY "1 " R.
    MOVE FUNCTION SUBSTITUTE("abcabc" C(1) C(2) C(3) "z") TO R.
    DISPLAY "1 " R.
    MOVE FUNCTION SUBSTITUTE("abcabc" FIRST C(ALL) "z") TO R.
    DISPLAY "2 " R.
    MOVE FUNCTION SUBSTITUTE("abcabc" FIRST C(1) C(2) C(3) "z") TO R.
    DISPLAY "2 " R.
    MOVE FUNCTION SUBSTITUTE(C(ALL)) TO R.
    DISPLAY "3 " R.
    MOVE FUNCTION SUBSTITUTE(C(1) C(2) C(3)) TO R.
    DISPLAY "3 " R.
    MOVE FUNCTION TRIM(B C(ALL)) TO R.
    DISPLAY "4 " R.
    MOVE FUNCTION TRIM(B C(1) C(2) C(3)) TO R.
    DISPLAY "4 " R.
    MOVE "keep" TO R.
    MOVE FUNCTION SUBSTITUTE("x" D(ALL)) TO R.
    DISPLAY "5 " R.
    MOVE 2 TO M.
    MOVE FUNCTION SUBSTITUTE("x" D(ALL)) TO R.
    DISPLAY "6 " R.
    STOP RUN.
