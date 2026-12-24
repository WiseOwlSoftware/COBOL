*>--- conformance-case
*> id: 2002-GR-A_1_2_3-12
*> rules: [2002-GR-A.1.2.3-12]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.3 GR12: "The content of the data item referenced by data-name-9 is set only by the MCS as part of the
*> execution of a RECEIVE statement" ACCEPT MESSAGE COUNT, ENABLE and DISABLE leave the X that the program put in the
*> end key, whether the queue is known or not. A compiler or a run time that sets the end key in one of them prints
*> another line. What the message control system knows is the implementor's to define, so the test uses only what holds
*> for every one.
IDENTIFICATION DIVISION.
PROGRAM-ID. ENDKEEP.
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
    MOVE "X" TO I-END
    ACCEPT ICD MESSAGE COUNT
    DISPLAY "AFTER ACCEPT [" I-END "]"
    ENABLE INPUT ICD
    DISPLAY "AFTER ENABLE [" I-END "]"
    DISABLE INPUT ICD
    DISPLAY "AFTER DISABLE [" I-END "]"
    STOP RUN.
