*>--- conformance-case
*> id: 2002-GR-A_2_3_3-5
*> rules: [2002-GR-A.2.3.3-5]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.2.3.3 GR5: "When the OUTPUT phrase is specified, the logical paths are activated for all destinations
*> specified by the content of each occurrence of data-name-5 up to and including the occurrence specified by the
*> content of data-name-1 of the area referenced by cd-name-1." The count is 2 and the table has three destinations. The
*> third error key keeps the 9 that the program put in it. After a second ENABLE the first two keys report a destination
*> that is already enabled (5) or unknown (1), so both were in the reach of the first one. An ENABLE that goes past the
*> count, or that handles the first destination only, prints another line. What the message control system knows is the
*> implementor's to define, so the test uses only what holds for every one.
IDENTIFICATION DIVISION.
PROGRAM-ID. ENACOUNT.
DATA DIVISION.
COMMUNICATION SECTION.
CD  OCD FOR OUTPUT
    DESTINATION COUNT IS O-CNT
    TEXT LENGTH IS O-LEN
    STATUS KEY IS O-STAT
    DESTINATION TABLE OCCURS 3 TIMES
    ERROR KEY IS O-ERR
    SYMBOLIC DESTINATION IS O-DEST.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE 2 TO O-CNT
    MOVE "D1" TO O-DEST (1)
    MOVE "D2" TO O-DEST (2)
    MOVE "D3" TO O-DEST (3)
    MOVE "9" TO O-ERR (1) O-ERR (2) O-ERR (3)
    ENABLE OUTPUT OCD
    DISPLAY "THIRD KEY [" O-ERR (3) "]"
    ENABLE OUTPUT OCD
    IF O-STAT (1:1) NOT = "9"
        AND (O-ERR (1) = "0" OR "9" OR O-ERR (2) = "0" OR "9")
        DISPLAY "NOT ENABLED BEFORE " O-ERR (1) O-ERR (2)
    ELSE
        DISPLAY "FIRST AND SECOND ENABLED OR UNKNOWN"
    END-IF
    DISPLAY "THIRD KEY [" O-ERR (3) "]"
    STOP RUN.
