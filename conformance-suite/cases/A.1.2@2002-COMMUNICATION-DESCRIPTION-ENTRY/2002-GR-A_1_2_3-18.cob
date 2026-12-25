*>--- conformance-case
*> id: 2002-GR-A_1_2_3-18
*> rules: [2002-GR-A.1.2.3-18, 2002-GR-A.1.2.3-21, 2002-GR-A.1.2.3-17]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*>---
*> §2002:A.1.2.3 GR18: "It is the responsibility of the user to ensure that the value of the data item referenced by
*> data-name-1 is valid at the time of execution of the SEND, PURGE, ENABLE OUTPUT, or DISABLE OUTPUT statement."
*> §2002:A.1.2.3 GR17: "an error condition is indicated, no action is taken for any destination". The program moves 3,
*> and later 0, to the count of an entry with two destinations. Nothing checks the value when it is moved; the statement
*> that uses it gives status 30, whatever destinations are known. A run time that corrects the count and goes on gives
*> another status.
IDENTIFICATION DIVISION.
PROGRAM-ID. USERCNT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  MSG PIC X(5) VALUE "HELLO".
COMMUNICATION SECTION.
CD  OCD FOR OUTPUT
    DESTINATION COUNT IS O-CNT
    TEXT LENGTH IS O-LEN
    STATUS KEY IS O-STAT
    DESTINATION TABLE OCCURS 2 TIMES
    ERROR KEY IS O-ERR
    SYMBOLIC DESTINATION IS O-DEST.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "D1" TO O-DEST (1)
    MOVE "D2" TO O-DEST (2)
    MOVE 5 TO O-LEN
    MOVE 3 TO O-CNT
    MOVE "ZZ" TO O-STAT
    SEND OCD FROM MSG WITH EMI
    DISPLAY "SEND, THREE OF TWO " O-STAT
    MOVE 0 TO O-CNT
    MOVE "ZZ" TO O-STAT
    ENABLE OUTPUT OCD
    DISPLAY "ENABLE, NONE " O-STAT
    STOP RUN.
