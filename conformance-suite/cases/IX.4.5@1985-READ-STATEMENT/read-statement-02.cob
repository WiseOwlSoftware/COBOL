      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_4_5_4-11
      *> rules: [1985-GR-IX.4.5.4-11]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.5.4 GR11 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDGR11.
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
       END PROGRAM RDGR11.
      *>--- test
      *> id: 1985-GR-IX_4_5_4-12
      *> rules: [1985-GR-IX.4.5.4-12]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.5.4 GR12 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXREAD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "IXREAD.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-FS       PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-FILE.
       IX-ERR-PARA.
           DISPLAY "USE PROCEDURE, STATUS " WS-FS.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001FIRST" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W1 INVALID KEY".
           MOVE "0003THIRD" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W3 INVALID KEY".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE NEXT AT END DISPLAY "N1 AT END".
           DISPLAY "READ NEXT " IX-KEY " " WS-FS.
           MOVE "0002" TO IX-KEY.
           READ IX-FILE
               INVALID KEY DISPLAY "READ 0002 INVALID KEY " WS-FS.
           READ IX-FILE NEXT
               AT END DISPLAY "N2 AT END " WS-FS
               NOT AT END DISPLAY "N2 READ " IX-KEY " " WS-FS.
           EXIT PROGRAM.
       END PROGRAM IXREAD.
