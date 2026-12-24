*>--- conformance-case
*> id: 2002-GR-A_1_2_3-14
*> rules: [2002-GR-A.1.2.3-14]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.3 GR14: "The MCS updates the content of the data item referenced by data-name-11 only as part of the
*> execution of an ACCEPT MESSAGE COUNT statement." ENABLE, RECEIVE and DISABLE leave the count that the program put in
*> the item. An ACCEPT MESSAGE COUNT that gives status 00 has replaced it. A run time that sets the count in one of the
*> other statements, or whose ACCEPT reports success and leaves the item, prints another line. What the message control
*> system knows is the implementor's to define, so the test uses only what holds for every one.
IDENTIFICATION DIVISION.
PROGRAM-ID. CNTKEEP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  BUF PIC X(5).
01  X6 PIC X(6).
COMMUNICATION SECTION.
CD  ICD FOR INPUT
    SYMBOLIC QUEUE IS I-Q
    SYMBOLIC SUB-QUEUE-1 IS I-Q1
    SYMBOLIC SUB-QUEUE-2 IS I-Q2
    SYMBOLIC SUB-QUEUE-3 IS I-Q3
    MESSAGE DATE IS I-DATE
    MESSAGE TIME IS I-TIME
    SYMBOLIC SOURCE IS I-SRC
    TEXT LENGTH IS I-LEN
    END KEY IS I-END
    STATUS KEY IS I-STAT
    MESSAGE COUNT IS I-CNT.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE SPACES TO I-Q1 I-Q2 I-Q3
    MOVE "Q1" TO I-Q
    MOVE "S1" TO I-SRC
    MOVE 123456 TO I-CNT
    ENABLE INPUT ICD
    MOVE I-CNT TO X6
    DISPLAY "AFTER ENABLE [" X6 "]"
    RECEIVE ICD MESSAGE INTO BUF
        NO DATA CONTINUE
    END-RECEIVE
    MOVE I-CNT TO X6
    DISPLAY "AFTER RECEIVE [" X6 "]"
    DISABLE INPUT ICD
    MOVE I-CNT TO X6
    DISPLAY "AFTER DISABLE [" X6 "]"
    MOVE "ZZ" TO I-STAT
    ACCEPT ICD MESSAGE COUNT
    IF I-STAT = "00" AND I-CNT = 123456
        DISPLAY "ACCEPT DOES NOT COUNT"
    ELSE
        DISPLAY "ACCEPT COUNTS OR REPORTS"
    END-IF
    STOP RUN.
