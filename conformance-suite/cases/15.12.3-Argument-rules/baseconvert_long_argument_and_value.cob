*>--- conformance-case
*> id: baseconvert_long_argument_and_value
*> rules: [AR-15.12.3-3]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:15.12.3 AR3: "The maximum length of the input argument shall
*> be such that neither it nor the returned value would exceed that
*> defined by the implementor for a data item." The program describes
*> an item of the length of the argument, 250, and one of the length of
*> the value, 1000. An implementation that takes both descriptions
*> allows data items of those lengths, so the rule allows the argument.
*> Each hexadecimal digit gives four binary ones: A is 1010 and 5 is
*> 0101. The value has 1000 characters and no exception condition is
*> set.
*> Fails if the function has a limit of its own below that of a data
*> item: a value cut, or EC-ARGUMENT-FUNCTION.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. BASELONG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 H PIC X(250) VALUE ALL "A5".
01 B PIC X(1000).
01 EXS PIC X(31).
PROCEDURE DIVISION.
MAIN-P.
    SET LAST EXCEPTION TO OFF
    MOVE FUNCTION BASECONVERT(H 16 2) TO B
    MOVE FUNCTION EXCEPTION-STATUS TO EXS
    IF B = ALL "10100101"
        DISPLAY "250 DIGITS TO 1000 OK"
    ELSE
        DISPLAY "250 DIGITS TO 1000 WRONG"
    END-IF
    IF FUNCTION LENGTH(FUNCTION BASECONVERT(H 16 2)) = 1000
        DISPLAY "LENGTH OK"
    ELSE
        DISPLAY "LENGTH WRONG"
    END-IF
    IF EXS = SPACES
        DISPLAY "NO CONDITION"
    ELSE
        DISPLAY "A CONDITION"
    END-IF
    STOP RUN.
