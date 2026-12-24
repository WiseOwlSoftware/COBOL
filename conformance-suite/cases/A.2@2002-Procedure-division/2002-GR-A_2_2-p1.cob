*>--- conformance-case
*> id: 2002-GR-A_2_2-p1
*> rules: [2002-GR-A.2.2-p1]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.2.2 p1: "The DISABLE statement notifies the message control system (MCS) to inhibit data transfer between
*> specified output queues and destinations for output or between specified sources and input queues for input or
*> between the program and one specified source or destination for input-output." Each of the three forms sets its
*> status key. If DISABLE OUTPUT gives 00 or 15, the destination is disabled, and a SEND to it does not give 00 but 10.
*> If the destination is unknown the same line is printed. A DISABLE that sets no key, or that reports success and does
*> not inhibit the transfer, prints another line. What the message control system knows is the implementor's to define,
*> so the test uses only what holds for every one.
IDENTIFICATION DIVISION.
PROGRAM-ID. DISABL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  MSG PIC X(5) VALUE "HELLO".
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
CD  OCD FOR OUTPUT
    DESTINATION COUNT IS O-CNT
    TEXT LENGTH IS O-LEN
    STATUS KEY IS O-STAT
    DESTINATION TABLE OCCURS 1 TIMES
    ERROR KEY IS O-ERR
    SYMBOLIC DESTINATION IS O-DEST.
CD  IOCD FOR I-O
    MESSAGE DATE IS IO-DATE
    MESSAGE TIME IS IO-TIME
    SYMBOLIC TERMINAL IS IO-TERM
    TEXT LENGTH IS IO-LEN
    END KEY IS IO-END
    STATUS KEY IS IO-STAT.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE SPACES TO I-Q1 I-Q2 I-Q3
    MOVE "Q1" TO I-Q
    MOVE "S1" TO I-SRC
    MOVE "T1" TO IO-TERM
    MOVE 1 TO O-CNT
    MOVE 5 TO O-LEN
    MOVE "D1" TO O-DEST (1)
    MOVE "ZZ" TO I-STAT O-STAT IO-STAT
    DISABLE INPUT ICD
    DISABLE OUTPUT OCD
    DISABLE I-O TERMINAL IOCD
    IF I-STAT = "ZZ" OR O-STAT = "ZZ" OR IO-STAT = "ZZ"
        DISPLAY "A STATUS KEY IS NOT SET " I-STAT O-STAT IO-STAT
    ELSE
        DISPLAY "STATUS KEYS SET"
    END-IF
    IF O-STAT = "00" OR "15"
        SEND OCD FROM MSG WITH EMI
        IF O-STAT = "10" OR O-STAT (1:1) = "9"
            DISPLAY "TRANSFER INHIBITED OR NO SUCH DESTINATION"
        ELSE
            DISPLAY "SEND AFTER DISABLE " O-STAT
        END-IF
    ELSE
        DISPLAY "TRANSFER INHIBITED OR NO SUCH DESTINATION"
    END-IF
    STOP RUN.
