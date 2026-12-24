*>--- conformance-case
*> id: 2002-GR-A_2_6_3-9
*> rules: [2002-GR-A.2.6.3-9]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.2.6.3 GR9: "If the content of the data item referenced by identifier-2 is other than 1, 2, or 3, and
*> identifier-1 is not specified, then an error is indicated by the value in the status key" The SEND has no FROM
*> phrase. With 0 in identifier-2, and with 7, which is interpreted as 0, the status key gives an error, whatever
*> destinations are known. A run time that takes 7 as an indicator, or that reports success for a SEND with neither data
*> nor indicator, prints 00.
IDENTIFICATION DIVISION.
PROGRAM-ID. NOIDENT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  IND PIC 9.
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
    MOVE 0 TO O-LEN
    MOVE "D1" TO O-DEST (1)
    MOVE "ZZ" TO O-STAT
    MOVE 0 TO IND
    SEND OCD WITH IND
    IF O-STAT = "00" OR "ZZ"
        DISPLAY "INDICATOR 0 " O-STAT
    ELSE
        DISPLAY "INDICATOR 0 IS AN ERROR"
    END-IF
    MOVE "ZZ" TO O-STAT
    MOVE 7 TO IND
    SEND OCD WITH IND
    IF O-STAT = "00" OR "ZZ"
        DISPLAY "INDICATOR 7 " O-STAT
    ELSE
        DISPLAY "INDICATOR 7 IS AN ERROR"
    END-IF
    STOP RUN.
