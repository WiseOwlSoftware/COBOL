*>--- conformance-case
*> id: 2002-GR-A_1_2_5-TA_2
*> rules: [2002-GR-A.1.2.5-TA.2, 2002-GR-A.1.2.5-p1]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.5 p1: "indicates the possible content of the data item referenced by data-name-4 for format 2 at the
*> completion of each statement shown" §2002:A.1.2.3 GR22: "the content of each occurrence of data-name-4, up to and
*> including the occurrence specified by the content of data-name-1, are updated". The program puts 9, a value the table
*> reserves, in the error key before each statement. After a statement that reports an error, the key holds a value that
*> table A.2 gives and does not reserve; after status 00 it is 0 or still 9. An error that leaves the key, or that sets
*> 7 to 9, prints another line. What the message control system knows is the implementor's to define, so the test uses
*> only what holds for every one.
IDENTIFICATION DIVISION.
PROGRAM-ID. ERRKEY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  MSG PIC X(5) VALUE "HELLO".
01  STMT PIC X(8).
COMMUNICATION SECTION.
CD  OCD FOR OUTPUT
    DESTINATION COUNT IS O-CNT
    TEXT LENGTH IS O-LEN
    STATUS KEY IS O-STAT
    DESTINATION TABLE OCCURS 1 TIMES
    ERROR KEY IS O-ERR
    SYMBOLIC DESTINATION IS O-DEST.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE 1 TO O-CNT
    MOVE 5 TO O-LEN
    MOVE "D1" TO O-DEST (1)
    MOVE "9" TO O-ERR (1)
    MOVE "ENABLE" TO STMT
    ENABLE OUTPUT OCD
    PERFORM CHECK-KEY
    MOVE "ENABLE2" TO STMT
    ENABLE OUTPUT OCD
    PERFORM CHECK-KEY
    MOVE "SEND" TO STMT
    SEND OCD FROM MSG WITH EMI
    PERFORM CHECK-KEY
    MOVE "DISABLE" TO STMT
    DISABLE OUTPUT OCD
    PERFORM CHECK-KEY
    MOVE "SEND2" TO STMT
    SEND OCD FROM MSG WITH EMI
    PERFORM CHECK-KEY
    STOP RUN.
CHECK-KEY.
    IF O-STAT = "00"
        IF O-ERR (1) = "0" OR "9"
            DISPLAY STMT "KEY FITS THE STATUS"
        ELSE
            DISPLAY STMT "NO ERROR, KEY " O-ERR (1)
        END-IF
    ELSE
        IF O-ERR (1) = "1" OR "2" OR "4" OR "5" OR "6"
            OR (O-ERR (1) IS ALPHABETIC-UPPER AND O-ERR (1) NOT = SPACE)
            OR (O-STAT (1:1) = "9" AND O-ERR (1) = "0")
            DISPLAY STMT "KEY FITS THE STATUS"
        ELSE
            DISPLAY STMT "STATUS " O-STAT " KEY " O-ERR (1)
        END-IF
    END-IF
    MOVE "9" TO O-ERR (1).
