*>--- conformance-case
*> id: 2002-GR-A_2_5_3-6
*> rules: [2002-GR-A.2.5.3-6]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.2.5.3 GR6: "The data items identified by cd-name-1 are appropriately updated by the message control system
*> (MCS) at each execution of a RECEIVE statement. (See A.1.2, Communication description entry.)" The status key is one
*> of these items. The program puts ZZ in it before each of two RECEIVE statements, and after each it holds a value that
*> table A.1 gives for RECEIVE, or an implementor-defined 9x. A run time that updates the key the first time only, or
*> not when no data came, prints LEAVES and the value. What the message control system knows is the implementor's to
*> define, so the test uses only what holds for every one.
IDENTIFICATION DIVISION.
PROGRAM-ID. RCVEACH.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  BUF PIC X(5).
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
    RECEIVE ICD MESSAGE INTO BUF
        NO DATA CONTINUE
    END-RECEIVE
    IF I-STAT = "00" OR "20" OR "21" OR I-STAT (1:1) = "9"
        DISPLAY "FIRST RECEIVE UPDATES"
    ELSE
        DISPLAY "FIRST RECEIVE LEAVES [" I-STAT "]"
    END-IF
    MOVE "ZZ" TO I-STAT
    RECEIVE ICD MESSAGE INTO BUF
        NO DATA CONTINUE
    END-RECEIVE
    IF I-STAT = "00" OR "20" OR "21" OR I-STAT (1:1) = "9"
        DISPLAY "SECOND RECEIVE UPDATES"
    ELSE
        DISPLAY "SECOND RECEIVE LEAVES [" I-STAT "]"
    END-IF
    STOP RUN.
