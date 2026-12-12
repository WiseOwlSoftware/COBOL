      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_4_5_2
      *> rules: [1985-FMT-IX.4.5.2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.5.2 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "IXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
           SELECT DY-FILE ASSIGN TO "IXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS DY-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05  IX-KEY       PIC X(3).
           05  IX-DATA      PIC X(5).
       FD  DY-FILE
           LABEL RECORDS ARE STANDARD.
       01  DY-REC.
           05  DY-KEY       PIC X(3).
           05  DY-DATA      PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC           PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "001" TO IX-KEY.
           MOVE "ALPHA" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE".
           MOVE "002" TO IX-KEY.
           MOVE "BRAVO" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE RECORD INTO WS-REC
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY WS-REC
           END-READ.
           READ IX-FILE RECORD INTO WS-REC
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY WS-REC
           END-READ.
           READ IX-FILE RECORD INTO WS-REC
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY WS-REC
           END-READ.
           CLOSE IX-FILE.
           OPEN INPUT DY-FILE.
           MOVE "002" TO DY-KEY.
           READ DY-FILE RECORD INTO WS-REC
               KEY IS DY-KEY
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY WS-REC
           END-READ.
           MOVE "009" TO DY-KEY.
           READ DY-FILE RECORD
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "FOUND"
           END-READ.
           MOVE "001" TO DY-KEY.
           READ DY-FILE
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY DY-DATA
           END-READ.
           READ DY-FILE NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY DY-DATA
           END-READ.
           READ DY-FILE NEXT
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY DY-DATA
           END-READ.
           CLOSE DY-FILE.
           EXIT PROGRAM.
       END PROGRAM RDTEST.
      *>--- test
      *> id: g85_f20_07
      *> rules: [1985-GR-IX.4.5.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.5.4 GR1 - a READ of an indexed file executes only on
      *> a file open in the input or I-O mode: "The file referenced by
      *> file-name-1 must be open in the input or I-O mode at the time
      *> this statement is executed." X has dynamic access, so both
      *> READ formats are exercised: the keyed READ (format 2) and READ
      *> NEXT (format 1). In the input and the I-O mode each succeeds,
      *> §1985:IX.1.3.4 "The input-output statement is successfully
      *> executed and no further information is available" = 00, with
      *> the record of the key asked for, or the next one (the keyed
      *> READ "sets the file position indicator to the value in the
      *> key of reference", §1985:IX.4.5.4 GR17, so READ NEXT after
      *> K001 gives K002; after OPEN it gives the first). Never opened
      *> and open in the output mode, each READ gets §1985:IX.1.3.4
      *> "The execution of a READ or START statement is attempted on a
      *> file not open in the input or I-O mode" = 47, and neither its
      *> INVALID KEY nor its AT END imperative runs (47 is a logic
      *> error). A compiler that refused the READ in the input or I-O
      *> mode, or let it through in another mode, fails a line.
      *> Continuing after a 4x status with no USE procedure is the
      *> implementor's choice (§1985:IX.1.3.4); WiseOwl continues.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2007.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "g85f2007.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD X.
       01 X-REC.
           02 X-KEY PIC X(4).
           02 X-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "K001" TO X-KEY
           READ X INVALID KEY DISPLAY "X-RINV" END-READ
           DISPLAY "NOTOPEN-READ=" ST
           READ X NEXT RECORD AT END DISPLAY "X-AT-END" END-READ
           DISPLAY "NOTOPEN-READNEXT=" ST
           OPEN OUTPUT X
           MOVE "K001" TO X-KEY
           MOVE "AAAA" TO X-DATA
           WRITE X-REC INVALID KEY DISPLAY "X-WINV" END-WRITE
           MOVE "K002" TO X-KEY
           MOVE "BBBB" TO X-DATA
           WRITE X-REC INVALID KEY DISPLAY "X-WINV" END-WRITE
           MOVE "K001" TO X-KEY
           READ X INVALID KEY DISPLAY "X-RINV" END-READ
           DISPLAY "OUTPUT-READ=" ST
           READ X NEXT RECORD AT END DISPLAY "X-AT-END" END-READ
           DISPLAY "OUTPUT-READNEXT=" ST
           CLOSE X
           OPEN INPUT X
           MOVE "K001" TO X-KEY
           MOVE SPACES TO X-DATA
           READ X INVALID KEY DISPLAY "X-RINV" END-READ
           DISPLAY "INPUT-READ=" ST " " X-REC
           READ X NEXT RECORD AT END DISPLAY "X-AT-END" END-READ
           DISPLAY "INPUT-READNEXT=" ST " " X-REC
           CLOSE X
           OPEN I-O X
           MOVE "K002" TO X-KEY
           MOVE SPACES TO X-DATA
           READ X INVALID KEY DISPLAY "X-RINV" END-READ
           DISPLAY "IO-READ=" ST " " X-REC
           CLOSE X
           OPEN I-O X
           READ X NEXT RECORD AT END DISPLAY "X-AT-END" END-READ
           DISPLAY "IO-READNEXT=" ST " " X-REC
           CLOSE X
           EXIT PROGRAM.
       END PROGRAM G85F2007.
      *>--- test
      *> id: 1985-GR-IX_4_5_4-11-use-85
      *> rules: [1985-GR-IX.4.5.4-1, 1985-GR-IX.4.5.4-11]
      *> accept: [85]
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
           EXIT PROGRAM.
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
           EXIT PROGRAM.
       END PROGRAM PB688815.
      *>--- test
      *> id: 1985-GR-IX_4_5_4-10
      *> rules: [1985-GR-IX.4.5.4-10]
      *> accept: [85]
      *>---
      *> §1985:IX.4.5.4 GR10 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATEND1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "IXF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IXF.
       ERR-PARA.
           DISPLAY "USE EXECUTED " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IXF.
           MOVE "0001" TO IX-KEY.
           MOVE "FIRST" TO IX-DATA.
           WRITE IX-REC.
           CLOSE IXF.
           OPEN INPUT IXF.
           READ IXF AT END DISPLAY "UNEXPECTED END".
           DISPLAY "READ1 " IX-KEY.
           READ IXF
               AT END DISPLAY "AT END " WS-STAT
               NOT AT END DISPLAY "NOT AT END"
           END-READ.
           DISPLAY "AFTER READ".
           CLOSE IXF.
           OPEN INPUT IXF.
           READ IXF AT END DISPLAY "UNEXPECTED END".
           DISPLAY "READ2 " IX-KEY.
           READ IXF
               NOT AT END DISPLAY "NOT AT END"
           END-READ.
           DISPLAY "AFTER USE".
           CLOSE IXF.
           EXIT PROGRAM.
       END PROGRAM ATEND1.
