*>--- conformance-case
*> id: pb7934_all_subscript_run_time_count
*> rules: [AR-15.3-p6, AR-15.3-p8, AR-15.3-p7]
*> accept: {from: 2023}
*> requires: [A.4.4]
*> portable: unverified
*> source-format: free
*>---
*> NOT PORTABLE: the text may be read to let a table (ALL) stand only for the argument
*> that a function repeats; that it may stand at argument-1 is the reading of WiseOwl
*> COBOL (D-ALL-SUBSCRIPT-ARGUMENTS). table-all-in-the-middle-of-the-arguments shows
*> the rules.
*> kb/Work PB7934 - a table (ALL) argument whose range is a run-time value,
*> as the whole argument list of a function that takes two arguments or
*> more. 15.3: "When ALL is specified as a subscript, the effect is as if
*> each table element associated with that subscript position were
*> specified"; the range of a table with an OCCURS DEPENDING ON clause "is
*> determined by the object of the OCCURS DEPENDING ON clause", and that of
*> a dynamic-capacity table is "from 1 to the current capacity of the
*> table". CONCAT's format is ( argument-1, argument-2 ... ) (15.18.2), so
*> three current elements are three arguments. A processor that counts the
*> written table as one argument refuses the program.
*>   ODO3, ODO2   N is 3, then 2.
*>   NEST         two ALL subscripts, the rightmost varying first, over
*>                three rows of two.
*>   DYN3         a table grown to 3 elements.
*>   MIX          the table between two written arguments.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7934.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 3.
01 G.
   05 W PIC X OCCURS 2 TO 5 TIMES DEPENDING ON N.
01 T.
   05 R OCCURS 1 TO 3 TIMES DEPENDING ON N.
      10 X PIC X OCCURS 2 TIMES.
01 D.
   05 E PIC X OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 5.
01 S PIC X(10).
PROCEDURE DIVISION.
MAIN.
    MOVE "abc" TO G
    MOVE "abcdef" TO T
    MOVE FUNCTION CONCAT(W(ALL)) TO S
    DISPLAY "ODO3=[" S "]"
    MOVE FUNCTION CONCAT(X(ALL ALL)) TO S
    DISPLAY "NEST=[" S "]"
    MOVE FUNCTION CONCAT("<" W(ALL) ">") TO S
    DISPLAY "MIX=[" S "]"
    MOVE 2 TO N
    MOVE FUNCTION CONCAT(W(ALL)) TO S
    DISPLAY "ODO2=[" S "]"
    MOVE "x" TO E(1)
    MOVE "y" TO E(2)
    MOVE "z" TO E(3)
    MOVE FUNCTION CONCAT(E(ALL)) TO S
    DISPLAY "DYN3=[" S "]"
    STOP RUN.
