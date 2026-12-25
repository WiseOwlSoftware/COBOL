*>--- conformance-case
*> id: pb7935_all_subscript_argument_1
*> rules: [AR-15.3-p6, AR-15.3-p8, FMT-15.87.2, FMT-15.96.2]
*> accept: {from: 2023}
*> portable: unverified
*> source-format: free
*>---
*> NOT PORTABLE: the text may be read to let a table (ALL) stand only for the argument
*> that a function repeats; that it may stand at argument-1 is the reading of WiseOwl
*> COBOL (D-ALL-SUBSCRIPT-ARGUMENTS).
*> kb/Work PB7935 - the ALL subscript in the place of argument-1. 15.3:
*> "When the definition of a function permits an argument to be repeated a
*> variable number of times, a table may be referenced by" the subscript
*> ALL. The condition is on the function's definition, not on the argument
*> the table stands at, and "the effect is as if each table element ... were
*> specified", in order. SUBSTITUTE repeats { argument-2 argument-3 }
*> (15.87.2) and TRIM repeats argument-2 (15.96.2).
*>   ONE    V is one element: SUBSTITUTE("aba" "a" "z") = zbz.
*>   THREE  SUBSTITUTE("aba" "aba" "xyz") = xyz.
*>   FST    a keyword after the table is before argument-2:
*>          SUBSTITUTE("aba" FIRST "a" "q") = qba.
*>   ODO    three current elements of one character: argument-1 "a" and the
*>          pair "a" "k" = k.
*>   MIX    the enumeration ends inside a pair: elements "a", "a" and the
*>          written "m" = m.
*>   LEAD   TRIM("  v  " LEADING) = "v  ".
*>   TRAIL  TRIM("  v  " TRAILING) = "  v".
*>   CHARS  TRIM("xyx" "x"), one table of a string and its trim character
*>          of one position: "x" trimmed of "x" is of zero length.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7935.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 W PIC X(3) OCCURS 3 TIMES.
01 H.
   05 V PIC X(3) OCCURS 1 TIMES.
01 B.
   05 P PIC X(5) OCCURS 1 TIMES.
01 N PIC 9 VALUE 3.
01 O.
   05 C PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
01 S PIC X(10).
PROCEDURE DIVISION.
MAIN.
    MOVE "aba" TO V(1)
    MOVE FUNCTION SUBSTITUTE(V(ALL) "a" "z") TO S
    DISPLAY "ONE=[" S "]"
    MOVE "abaabaxyz" TO G
    MOVE FUNCTION SUBSTITUTE(W(ALL)) TO S
    DISPLAY "THREE=[" S "]"
    MOVE FUNCTION SUBSTITUTE(V(ALL) FIRST "a" "q") TO S
    DISPLAY "FST=[" S "]"
    MOVE "a" TO C(1)
    MOVE "a" TO C(2)
    MOVE "k" TO C(3)
    MOVE FUNCTION SUBSTITUTE(C(ALL)) TO S
    DISPLAY "ODO=[" S "]"
    MOVE 2 TO N
    MOVE FUNCTION SUBSTITUTE(C(ALL) "m") TO S
    DISPLAY "MIX=[" S "]"
    MOVE "  v  " TO P(1)
    MOVE SPACES TO S
    STRING "<" FUNCTION TRIM(P(ALL) LEADING) ">" DELIMITED BY SIZE INTO S
    DISPLAY "LEAD=[" S "]"
    MOVE SPACES TO S
    STRING "<" FUNCTION TRIM(P(ALL) TRAILING) ">" DELIMITED BY SIZE INTO S
    DISPLAY "TRAIL=[" S "]"
    MOVE SPACES TO S
    STRING "<" FUNCTION TRIM(C(ALL)) ">" DELIMITED BY SIZE INTO S
    DISPLAY "CHARS=[" S "]"
    STOP RUN.
