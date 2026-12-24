*>--- conformance-case
*> id: 2002-GR-A_1_2_3-16
*> rules: [2002-GR-A.1.2.3-16]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.3 GR16: "A record area of contiguous alphanumeric character positions is allocated for each output CD
*> according to the following formula: (10 plus (13 times integer-1))." The 36 positions of an entry with two
*> destinations are written through the record described after the entry and read through each data-name. Then minus 3
*> is moved to the two counts, and the record shows the digits at their positions and no sign. Another order or size of
*> the items, an occurrence of other than 13 positions, or a count with an operational sign prints another line.
IDENTIFICATION DIVISION.
PROGRAM-ID. OCDLAY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  ALL-36.
    05  FILLER PIC X(4)  VALUE "1234".
    05  FILLER PIC X(4)  VALUE "5678".
    05  FILLER PIC X(2)  VALUE "Aa".
    05  FILLER PIC X     VALUE "B".
    05  FILLER PIC X(12) VALUE "CCCCCCCCCCCc".
    05  FILLER PIC X     VALUE "D".
    05  FILLER PIC X(12) VALUE "EEEEEEEEEEEe".
01  X4 PIC X(4).
01  Y4 PIC X(4).
COMMUNICATION SECTION.
CD  OCD FOR OUTPUT
    DESTINATION COUNT IS O-CNT
    TEXT LENGTH IS O-LEN
    STATUS KEY IS O-STAT
    DESTINATION TABLE OCCURS 2 TIMES
    ERROR KEY IS O-ERR
    SYMBOLIC DESTINATION IS O-DEST.
01  O-REC PIC X(36).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE ALL-36 TO O-REC
    MOVE O-CNT TO X4
    MOVE O-LEN TO Y4
    DISPLAY "[" X4 "][" Y4 "][" O-STAT "]"
    DISPLAY "[" O-ERR (1) "][" O-DEST (1) "]"
    DISPLAY "[" O-ERR (2) "][" O-DEST (2) "]"
    MOVE SPACES TO O-REC
    MOVE -3 TO O-CNT O-LEN
    MOVE "Z" TO O-ERR (2)
    DISPLAY "[" O-REC (1:8) "][" O-REC (24:1) "]"
    IF O-CNT = 3 AND O-LEN = 3
        DISPLAY "NO SIGN"
    ELSE
        DISPLAY "A SIGN IS KEPT"
    END-IF
    STOP RUN.
