      *>--- conformance-case
      *> id: 1985-GR-IX_4_5_4-11-use-85
      *> rules: [1985-GR-IX.4.5.4-1, 1985-GR-IX.4.5.4-11,
      *>     1985-GR-IX.1.3.4-L2.5, 1985-GR-IX.4.4.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.4 GR1: "The file referenced by file-name-1 must
      *> be open in the input or I-O mode at the time this statement is
      *> executed." §1985:IX.4.5.4 GR11: "the AT END phrase or the
      *> INVALID KEY phrase is ignored, if specified" A random READ
      *> INTO and a READ NEXT of a file open for input succeed (the
      *> phrases are ignored, status 00); the same READ after the file
      *> was closed ends with status 47 (§1985:IX.1.3.4 GRL2.5f). A
      *> use-ends-run test (kb/Work PB6888): the one critical status is
      *> shown inside the USE procedure, which ends the run unit with
      *> STOP RUN, so what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688815.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IDX-REC.
           05  IDX-KEY     PIC X.
           05  IDX-DATA    PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT         PIC XX.
       01  WS-REC.
           05  WS-KEY      PIC X.
           05  WS-DATA     PIC X(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IDX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE.
           MOVE "A" TO IDX-KEY.
           MOVE "ALPHA" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE A FAILED".
           MOVE "B" TO IDX-KEY.
           MOVE "BRAVO" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE B FAILED".
           MOVE "C" TO IDX-KEY.
           MOVE "CHARL" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE C FAILED".
           CLOSE IDX-FILE.
           OPEN INPUT IDX-FILE.
           MOVE SPACES TO WS-REC.
           MOVE "B" TO IDX-KEY.
           READ IDX-FILE INTO WS-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "FOUND " WS-DATA " " WS-STAT
           END-READ.
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NEXT " IDX-DATA " " WS-STAT
           END-READ.
           CLOSE IDX-FILE.
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NOT AT END"
           END-READ.
           STOP RUN.
