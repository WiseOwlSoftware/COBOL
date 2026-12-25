*>--- conformance-case
*> id: pb337-return-into-strong-record-areas-control
*> rules: [SR-14.9.34.3-3, 2014-SR-14.9.32.2-3, 2002-SR-14.8.32.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb337-return-into-strong-record-areas:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB337N4-C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "pb337n4s.tmp".
DATA DIVISION.
FILE SECTION.
SD SF.
01 S-REC.
   05 S-K PIC X(6).
01 PLAIN.
   05 P-K PIC X(6).
WORKING-STORAGE SECTION.
01 TA IS TYPEDEF STRONG.
   05 TA-K PIC X(6).
01 WS-RECV PIC X(6).
PROCEDURE DIVISION.
MAIN.
    SORT SF ASCENDING S-K
        INPUT PROCEDURE IS FEED
        OUTPUT PROCEDURE IS DRAIN
    STOP RUN.
FEED.
    MOVE "1ONE  " TO S-REC
    RELEASE S-REC.
DRAIN.
    RETURN SF INTO WS-RECV
        AT END CONTINUE
    END-RETURN
    DISPLAY "INTO=" WS-RECV.
