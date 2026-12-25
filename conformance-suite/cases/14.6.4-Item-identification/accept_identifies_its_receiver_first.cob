*>--- conformance-case
*> id: accept_identifies_its_receiver_first
*> rules: [GR-14.6.4-p2, GR-8.4.2.3.4-2, 2014-GR-14.6.4-p2, 2014-GR-8.4.1.2.3-2, 2002-GR-14.5.4-p2, 2002-GR-8.4.1.2.3-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*> stdin: accept_identifies_its_receiver_first.dat
*>---
*> kb/Work PB9731. "the identifiers within a statement are evaluated in left
*> to right order as the first operation of the execution of that statement"
*> (2023:14.6.4, 2014:14.6.4, 2002:14.5.4), and the evaluation of subscripts
*> and of the reference modifier is a step of it. ACCEPT has no rule that says
*> otherwise, so a receiver whose subscript is out of range
*> (EC-BOUND-SUBSCRIPT, 2023:8.4.2.3.4 GR2) or whose reference modification is
*> (EC-BOUND-REF-MOD, 2023:8.4.3.3.4) ends the statement before the device
*> transfers any data, and the next ACCEPT receives the data that is
*> still there. Four statements fail, each followed by one that receives a line:
*> the four lines come in their order. Fails if a line is requested first and
*> the receiver is looked at when the line is stored: the line is lost.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCIDFST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 OUTSIDE PIC 9 VALUE 9.
01 KEPT-TABLE.
   05 KEPT PIC X(5) OCCURS 3 VALUE "-----".
01 KEPT-ITEM PIC X(5) VALUE "=====".
01 RECEIVED PIC X(5).
PROCEDURE DIVISION.
DECLARATIVES.
TAKES SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT EC-BOUND-REF-MOD.
TP.
    DISPLAY "  " FUNCTION EXCEPTION-STATUS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
P1.
>>TURN EC-BOUND-SUBSCRIPT EC-BOUND-REF-MOD CHECKING ON
    DISPLAY "SUBSCRIPT"
    ACCEPT KEPT(OUTSIDE)
    ACCEPT RECEIVED
    DISPLAY "  " RECEIVED
    DISPLAY "LEFTMOST POSITION"
    ACCEPT KEPT-ITEM(OUTSIDE:1)
    ACCEPT RECEIVED
    DISPLAY "  " RECEIVED
    DISPLAY "LENGTH"
    ACCEPT KEPT-ITEM(1:OUTSIDE)
    ACCEPT RECEIVED
    DISPLAY "  " RECEIVED
    DISPLAY "LEFTMOST POSITION OF A TABLE ELEMENT"
    ACCEPT KEPT(2)(OUTSIDE:1)
    ACCEPT RECEIVED
    DISPLAY "  " RECEIVED
    DISPLAY "UNCHANGED"
    DISPLAY "  " KEPT-TABLE " " KEPT-ITEM
    STOP RUN.
END PROGRAM ACCIDFST.
