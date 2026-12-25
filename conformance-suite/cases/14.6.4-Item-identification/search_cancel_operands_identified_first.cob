*>--- conformance-case
*> id: search_cancel_operands_identified_first
*> rules: [GR-14.6.4-p2, GR-8.4.2.3.4-2, 2014-GR-14.6.4-p2, 2014-GR-8.4.1.2.3-2, 2002-GR-14.5.4-p2, 2002-GR-8.4.1.2.3-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> kb/Work PB9731. "the identifiers within a statement are evaluated in left
*> to right order as the first operation of the execution of that statement"
*> (2023:14.6.4, 2014:14.6.4, 2002:14.5.4). A subscript above the highest
*> permissible occurrence number sets EC-BOUND-SUBSCRIPT (2023:8.4.2.3.4 GR2),
*> which is fatal; the RESUME of the exception procedure leaves the statement
*> before it has any effect:
*>  - SEARCH: the condition of the WHEN phrase, which would be true at the
*>    first element, is not tested, and AT END is not executed. Fails if the
*>    item of the VARYING phrase is looked at only when it is incremented.
*>    In range, the item is one item for the whole search: N(J) is N(1) when
*>    the search begins, and J is N(1) too. Two increments make it 3 and
*>    change no other element. Fails with 221 if N(J) is identified again at each.
*>  - CANCEL: the program of the first operand is not canceled, so its next CALL
*>    finds the count it left. Fails if each operand is evaluated only after the
*>    program before it has been canceled. With subscripts in range the
*>    same statement cancels both programs, and each counts from 1 again.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCANID1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 OUTSIDE PIC 9 VALUE 9.
01 LETTERS VALUE "ABCD".
   05 X PIC X OCCURS 4 INDEXED BY IX.
01 COUNTS VALUE "111".
   05 N PIC 9 OCCURS 3.
01 J REDEFINES COUNTS PIC 9.
01 NAMES VALUE "SRCANID2SRCANID3".
   05 PROGRAM-NAME PIC X(8) OCCURS 2.
PROCEDURE DIVISION.
DECLARATIVES.
TAKES SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
TP.
    DISPLAY "  " FUNCTION EXCEPTION-STATUS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
P1.
>>TURN EC-BOUND-SUBSCRIPT CHECKING ON
    DISPLAY "SEARCH"
    SET IX TO 1
    SEARCH X VARYING N(OUTSIDE)
        AT END DISPLAY "  AT END"
        WHEN X(IX) = "A" DISPLAY "  WHEN"
    END-SEARCH
    DISPLAY "  " COUNTS
    DISPLAY "SEARCH, IN RANGE"
    SEARCH X VARYING N(J)
        AT END DISPLAY "  AT END"
        WHEN X(IX) = "C" DISPLAY "  WHEN"
    END-SEARCH
    DISPLAY "  " COUNTS
    CALL "SRCANID2"
    CALL "SRCANID3"
    DISPLAY "CANCEL"
    CANCEL PROGRAM-NAME(1) PROGRAM-NAME(OUTSIDE)
    CALL "SRCANID2"
    DISPLAY "CANCEL, A LITERAL FIRST"
    CANCEL "SRCANID2" PROGRAM-NAME(OUTSIDE) "SRCANID3"
    CALL "SRCANID2"
    CALL "SRCANID3"
    DISPLAY "CANCEL, IN RANGE"
    CANCEL PROGRAM-NAME(1) PROGRAM-NAME(2)
    CALL "SRCANID2"
    CALL "SRCANID3"
    STOP RUN.
END PROGRAM SRCANID1.

IDENTIFICATION DIVISION.
PROGRAM-ID. SRCANID2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CALLS PIC 9 VALUE 0.
01 SHOWN PIC X.
PROCEDURE DIVISION.
P1.
    ADD 1 TO CALLS
    MOVE CALLS TO SHOWN
    DISPLAY "  SECOND PROGRAM, CALL " SHOWN
    GOBACK.
END PROGRAM SRCANID2.

IDENTIFICATION DIVISION.
PROGRAM-ID. SRCANID3.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CALLS PIC 9 VALUE 0.
01 SHOWN PIC X.
PROCEDURE DIVISION.
P1.
    ADD 1 TO CALLS
    MOVE CALLS TO SHOWN
    DISPLAY "  THIRD PROGRAM, CALL " SHOWN
    GOBACK.
END PROGRAM SRCANID3.
