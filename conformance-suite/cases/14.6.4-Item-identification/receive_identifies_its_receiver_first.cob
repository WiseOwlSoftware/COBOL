*>--- conformance-case
*> id: receive_identifies_its_receiver_first
*> rules: [GR-14.6.4-p2]
*> accept: {from: 2023}
*> requires: [A.3-4, A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:14.6.4: "Unless otherwise specified, item identification is done
*> for an identifier as the first step in the evaluation of that identifier
*> and the identifiers within a statement are evaluated in left to right
*> order as the first operation of the execution of that statement." No
*> rule of the RECEIVE statement (§2023:14.9.31.4) says otherwise, so the
*> subscript of the receiver, 7 in a table of three occurrences, sets
*> EC-BOUND-SUBSCRIPT to exist (§2023:8.4.2.3.4) before the statement
*> waits, whether a message comes or not. No run unit sends one; the
*> CONTINUE phrase ends a RECEIVE that waits all the same.
*> Fails if the receiver is identified only when a message has arrived
*> (kb/Work PB9731).
>>TURN EC-BOUND-SUBSCRIPT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. RCVIDFST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 MT USAGE MESSAGE-TAG.
01 BUFS.
    05 BUF PIC X(8) OCCURS 3 TIMES VALUE "HELLO".
01 LEN PIC 9(4) VALUE 0.
01 I PIC 9 VALUE 7.
01 STAT PIC X(31).
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
H-P.
    MOVE FUNCTION EXCEPTION-STATUS TO STAT
    DISPLAY "CONDITION " STAT
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    RECEIVE FROM MT GIVING BUF (I) LEN CONTINUE AFTER 1 SECONDS.
    DISPLAY "END".
    STOP RUN.
