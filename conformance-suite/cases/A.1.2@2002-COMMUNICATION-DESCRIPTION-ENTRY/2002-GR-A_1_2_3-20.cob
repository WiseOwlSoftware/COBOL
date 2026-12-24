*>--- conformance-case
*> id: 2002-GR-A_1_2_3-20
*> rules: [2002-GR-A.1.2.3-20]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.3 GR20: "Each occurrence of the data item referenced by data-name-5 contains a symbolic destination name
*> previously known to the MCS. These symbolic destination names shall follow the rules for the formation of
*> system-names." A name of spaces follows no rule for the formation of a system-name, so it is a destination of no
*> implementation. The SEND gives status 20 (one or more destinations unknown) and the error key 1, or a value that the
*> implementor defines (9x, A to Z). A run time that takes any content as a destination gives 00, and one that does not
*> set the error key leaves the 9.
IDENTIFICATION DIVISION.
PROGRAM-ID. SPACEDST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  MSG PIC X(5) VALUE "HELLO".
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
    MOVE SPACES TO O-DEST (1)
    MOVE "ZZ" TO O-STAT
    MOVE "9" TO O-ERR (1)
    SEND OCD FROM MSG WITH EMI
    IF O-STAT = "20" OR O-STAT (1:1) = "9"
        DISPLAY "NOT A DESTINATION"
    ELSE
        DISPLAY "STATUS " O-STAT
    END-IF
    IF O-ERR (1) = "1" OR (O-ERR (1) IS ALPHABETIC-UPPER AND O-ERR (1) NOT = SPACE)
        DISPLAY "ERROR KEY SET"
    ELSE
        DISPLAY "ERROR KEY " O-ERR (1)
    END-IF
    STOP RUN.
