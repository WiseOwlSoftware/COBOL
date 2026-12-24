*>--- conformance-case
*> id: 2002-GR-A_1_2_3-13
*> rules: [2002-GR-A.1.2.3-13]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.3 GR13: "The content of the data item referenced by data-name-10 indicates the status condition of the
*> previously executed RECEIVE, ACCEPT MESSAGE COUNT, ENABLE INPUT, or DISABLE INPUT statement." Before each of the four
*> statements the program puts ZZ in the status key. After it, the key holds one of the values that table A.1 gives for
*> the statement, or an implementor-defined 9x. A statement that leaves the key, or that sets a value the table does not
*> give for it, prints LEAVES and the value. What the message control system knows is the implementor's to define, so
*> the test uses only what holds for every one.
IDENTIFICATION DIVISION.
PROGRAM-ID. STATSET.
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
        DISPLAY "RECEIVE SETS IT"
    ELSE
        DISPLAY "RECEIVE LEAVES [" I-STAT "]"
    END-IF
    MOVE "ZZ" TO I-STAT
    ACCEPT ICD MESSAGE COUNT
    IF I-STAT = "00" OR "20" OR I-STAT (1:1) = "9"
        DISPLAY "ACCEPT SETS IT"
    ELSE
        DISPLAY "ACCEPT LEAVES [" I-STAT "]"
    END-IF
    MOVE "ZZ" TO I-STAT
    ENABLE INPUT ICD
    IF I-STAT = "00" OR "15" OR "20" OR "80"
        OR I-STAT (1:1) = "9"
        DISPLAY "ENABLE SETS IT"
    ELSE
        DISPLAY "ENABLE LEAVES [" I-STAT "]"
    END-IF
    MOVE "ZZ" TO I-STAT
    DISABLE INPUT ICD
    IF I-STAT = "00" OR "15" OR "20" OR "80"
        OR I-STAT (1:1) = "9"
        DISPLAY "DISABLE SETS IT"
    ELSE
        DISPLAY "DISABLE LEAVES [" I-STAT "]"
    END-IF
    STOP RUN.
