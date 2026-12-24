*>--- conformance-case
*> id: 2002-GR-A_1_2_3-2
*> rules: [2002-GR-A.1.2.3-2]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.3 GR2: "For each input CD entry, a record area of 87 contiguous alphanumeric character positions is
*> allocated." The 87 positions are written through the record described after the entry and read through each
*> data-name. Then minus 7 is moved to the four numeric items, and the record shows the digits at their positions and no
*> sign. Another order or size of the items, or an item with an operational sign, prints another line.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICDLAY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  ALL-87.
    05  FILLER PIC X(12) VALUE "AAAAAAAAAAAa".
    05  FILLER PIC X(12) VALUE "BBBBBBBBBBBb".
    05  FILLER PIC X(12) VALUE "CCCCCCCCCCCc".
    05  FILLER PIC X(12) VALUE "DDDDDDDDDDDd".
    05  FILLER PIC X(6)  VALUE "123456".
    05  FILLER PIC X(8)  VALUE "23456789".
    05  FILLER PIC X(12) VALUE "EEEEEEEEEEEe".
    05  FILLER PIC X(4)  VALUE "3456".
    05  FILLER PIC X     VALUE "F".
    05  FILLER PIC X(2)  VALUE "Gg".
    05  FILLER PIC X(6)  VALUE "456789".
01  X4 PIC X(4).
01  X6 PIC X(6).
01  X8 PIC X(8).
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
01  I-REC PIC X(87).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE ALL-87 TO I-REC
    DISPLAY "[" I-Q "][" I-Q1 "][" I-Q2 "][" I-Q3 "]"
    MOVE I-DATE TO X6
    MOVE I-TIME TO X8
    DISPLAY "[" X6 "][" X8 "][" I-SRC "]"
    MOVE I-LEN TO X4
    DISPLAY "[" X4 "][" I-END "][" I-STAT "]"
    MOVE I-CNT TO X6
    DISPLAY "[" X6 "]"
    MOVE SPACES TO I-REC
    MOVE -7 TO I-DATE I-TIME I-LEN I-CNT
    DISPLAY "[" I-REC (49:14) "][" I-REC (75:4) "][" I-REC (82:6)
        "]"
    IF I-DATE = 7 AND I-TIME = 7 AND I-LEN = 7 AND I-CNT = 7
        DISPLAY "NO SIGN"
    ELSE
        DISPLAY "A SIGN IS KEPT"
    END-IF
    STOP RUN.
