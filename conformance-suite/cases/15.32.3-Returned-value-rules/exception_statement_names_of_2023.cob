*>--- conformance-case
*> id: exception_statement_names_of_2023
*> rules: [RV-15.32.3-3]
*> accept: {from: 2023}
*> requires: [A.3-4, A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.32.3 RV3: "The names of the statements are given in Table 12,
*> Procedural statements, in the column labeled 'Statement name'."
*> 2014-RV-15_29_2-3 and the two beside it show the names that earlier
*> editions have too. Here are CONTINUE, whose AFTER phrase has a value
*> less than zero (§2023:14.9.9.4 GR1), and SEND and RECEIVE, each of which
*> refers to occurrence 7 of a table of three, SEND in the message and
*> RECEIVE in the seconds of its CONTINUE phrase: "the identifiers within a
*> statement are evaluated in left to right order as the first operation of
*> the execution of that statement" (§2023:14.6.4).
*> Fails if a name is not that of the table, or is that of another
*> statement.
>>TURN EC-BOUND-SUBSCRIPT EC-CONTINUE CHECKING ON WITH LOCATION
IDENTIFICATION DIVISION.
PROGRAM-ID. STMN23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 STM PIC X(63).
01 MT USAGE MESSAGE-TAG.
01 I PIC 9 VALUE 7.
01 WAIT PIC S9 VALUE -1.
01 SECS.
    05 SEC PIC 9 OCCURS 3 TIMES VALUE 1.
01 BUFS.
    05 BUF PIC X(8) OCCURS 3 TIMES VALUE "HELLO".
01 LEN PIC 9(4).
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT EC-CONTINUE.
H-P.
    MOVE FUNCTION EXCEPTION-STATEMENT TO STM
    DISPLAY "[" STM "]"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    CONTINUE AFTER WAIT SECONDS.
    SEND TO MT FROM BUF (I) END-SEND.
    RECEIVE FROM MT GIVING BUF (1) LEN CONTINUE AFTER SEC (I) SECONDS.
    DISPLAY "END".
    STOP RUN.
