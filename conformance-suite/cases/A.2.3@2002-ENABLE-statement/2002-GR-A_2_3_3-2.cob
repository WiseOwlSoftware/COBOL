*>--- conformance-case
*> id: 2002-GR-A_2_3_3-2
*> rules: [2002-GR-A.2.3.3-2]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.2.3.3 GR2: "When the INPUT phrase without the optional word TERMINAL is specified, the logical paths between
*> the queue and sub-queues specified by the contents of data-name-1 (SYMBOLIC QUEUE) through data-name-4 (SYMBOLIC
*> SUB-QUEUE-3) of the area referenced by cd-name-1 and all the associated sources are activated." If ENABLE INPUT gives
*> 00 or 15, the paths of the queue are active, so the DISABLE INPUT that follows does its work and gives 00, not 15. If
*> the queue is unknown the same line is printed. An ENABLE that reports success and activates nothing prints the status
*> of the DISABLE. What the message control system knows is the implementor's to define, so the test uses only what
*> holds for every one.
IDENTIFICATION DIVISION.
PROGRAM-ID. QENABLE.
DATA DIVISION.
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
    MOVE "ZZ" TO I-STAT
    ENABLE INPUT ICD
    IF I-STAT = "00" OR "15"
        MOVE "ZZ" TO I-STAT
        DISABLE INPUT ICD
        IF I-STAT = "00" OR I-STAT (1:1) = "9"
            DISPLAY "ENABLED OR NO SUCH QUEUE"
        ELSE
            DISPLAY "ENABLE THEN DISABLE " I-STAT
        END-IF
    ELSE
        IF I-STAT = "ZZ"
            DISPLAY "NO STATUS"
        ELSE
            DISPLAY "ENABLED OR NO SUCH QUEUE"
        END-IF
    END-IF
    STOP RUN.
