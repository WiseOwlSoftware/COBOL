*>--- conformance-case
*> id: 2002-GR-A_2_3_3-1
*> rules: [2002-GR-A.2.3.3-1]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.2.3.3 GR1: "No action is taken when an ENABLE statement is executed that specifies a source or destination
*> that is already connected, except that the value in the status key data item indicates this condition." Each of the
*> three forms is executed twice. If the first gives 00 or 15, the source or destination is connected, so the second
*> gives 15. If the name is unknown the same line is printed. A second ENABLE that gives 00 for a connection that exists
*> prints the two values. What the message control system knows is the implementor's to define, so the test uses only
*> what holds for every one.
IDENTIFICATION DIVISION.
PROGRAM-ID. ENATWICE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  ST1 PIC XX.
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
    MOVE "D1" TO O-DEST (1)
    MOVE "ZZ" TO I-STAT O-STAT IO-STAT
    ENABLE INPUT ICD
    MOVE I-STAT TO ST1
    MOVE "ZZ" TO I-STAT
    ENABLE INPUT ICD
    IF (ST1 = "00" OR "15") AND I-STAT NOT = "15"
        DISPLAY "INPUT " ST1 " THEN " I-STAT
    ELSE
        DISPLAY "INPUT AGREES"
    END-IF
    ENABLE OUTPUT OCD
    MOVE O-STAT TO ST1
    MOVE "ZZ" TO O-STAT
    ENABLE OUTPUT OCD
    IF (ST1 = "00" OR "15") AND O-STAT NOT = "15"
        DISPLAY "OUTPUT " ST1 " THEN " O-STAT
    ELSE
        DISPLAY "OUTPUT AGREES"
    END-IF
    ENABLE I-O TERMINAL IOCD
    MOVE IO-STAT TO ST1
    MOVE "ZZ" TO IO-STAT
    ENABLE I-O TERMINAL IOCD
    IF (ST1 = "00" OR "15") AND IO-STAT NOT = "15"
        DISPLAY "I-O " ST1 " THEN " IO-STAT
    ELSE
        DISPLAY "I-O AGREES"
    END-IF
    STOP RUN.
