*>--- conformance-case
*> id: 2002-GR-A_1_2_3-26
*> rules: [2002-GR-A.1.2.3-26, 2002-GR-A.1.2.3-27]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.3 GR26: "The content of the data item referenced by data-name-1 is updated only by the MCS as part of the
*> execution of a RECEIVE statement." §2002:A.1.2.3 GR27: "The content of the data item referenced by data-name-2 is
*> updated only by the MCS as part of the execution of the RECEIVE statement." ENABLE, SEND, PURGE and DISABLE leave the
*> date and the time that the program put in the items, whatever status they give. A run time that puts the present date
*> or time in one of them, or that clears them, prints another line.
IDENTIFICATION DIVISION.
PROGRAM-ID. DTKEEP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  MSG PIC X(5) VALUE "HELLO".
01  X6 PIC X(6).
01  X8 PIC X(8).
COMMUNICATION SECTION.
CD  IOCD FOR I-O
    MESSAGE DATE IS IO-DATE
    MESSAGE TIME IS IO-TIME
    SYMBOLIC TERMINAL IS IO-TERM
    TEXT LENGTH IS IO-LEN
    END KEY IS IO-END
    STATUS KEY IS IO-STAT.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "T1" TO IO-TERM
    MOVE 991231 TO IO-DATE
    MOVE 23595999 TO IO-TIME
    MOVE 5 TO IO-LEN
    ENABLE I-O TERMINAL IOCD
    MOVE IO-DATE TO X6
    MOVE IO-TIME TO X8
    DISPLAY "AFTER ENABLE [" X6 "][" X8 "]"
    SEND IOCD FROM MSG WITH ESI
    MOVE IO-DATE TO X6
    MOVE IO-TIME TO X8
    DISPLAY "AFTER SEND [" X6 "][" X8 "]"
    PURGE IOCD
    MOVE IO-DATE TO X6
    MOVE IO-TIME TO X8
    DISPLAY "AFTER PURGE [" X6 "][" X8 "]"
    DISABLE I-O TERMINAL IOCD
    MOVE IO-DATE TO X6
    MOVE IO-TIME TO X8
    DISPLAY "AFTER DISABLE [" X6 "][" X8 "]"
    STOP RUN.
