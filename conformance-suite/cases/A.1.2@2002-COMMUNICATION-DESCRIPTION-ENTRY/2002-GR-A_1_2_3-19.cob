*>--- conformance-case
*> id: 2002-GR-A_1_2_3-19
*> rules: [2002-GR-A.1.2.3-19]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.3 GR19: "As part of the execution of a SEND statement, the MCS will interpret the content of the data
*> item referenced by data-name-2 to be the user's indication of the number of leftmost alphanumeric character positions
*> of the data item referenced by the identifier in the associated SEND statement from which data is to be transferred."
*> §2002:A.2.6.3 GR3: "an error is indicated by the value of the status key data item". With a text length of 6 for an
*> item of 5 characters, and with a text length of 0, the SEND does not give 00 (table A.1, status 50 and 60), whether
*> the destination is known or not. A run time that ignores the text length and sends the whole item gives 00 for a
*> known destination.
IDENTIFICATION DIVISION.
PROGRAM-ID. LENGTHUI.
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
    MOVE "D1" TO O-DEST (1)
    MOVE 6 TO O-LEN
    MOVE "ZZ" TO O-STAT
    SEND OCD FROM MSG WITH EMI
    IF O-STAT = "00" OR "ZZ"
        DISPLAY "SIX OF FIVE CHARACTERS SENT " O-STAT
    ELSE
        DISPLAY "SIX OF FIVE CHARACTERS REFUSED"
    END-IF
    MOVE 0 TO O-LEN
    MOVE "ZZ" TO O-STAT
    SEND OCD FROM MSG
    IF O-STAT = "00" OR "ZZ"
        DISPLAY "NO CHARACTERS SENT " O-STAT
    ELSE
        DISPLAY "NO CHARACTERS REFUSED"
    END-IF
    STOP RUN.
