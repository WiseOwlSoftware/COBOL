      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f25_01-use-85
      *> rules: [1985-GR-IX.4.3.4-2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.3.4 GR2: "the last input-output statement executed
      *> for file-name-1 prior to the execution of the DELETE statement
      *> must have been a successfully executed READ statement."
      *> §1985:IX.1.3.4 p3: "any that begin with the digit 3 or 4" In
      *> the sequential access mode a DELETE after two READs removes
      *> the record the second READ made available (K002); a DELETE
      *> straight after a DELETE has no successful READ before it and
      *> ends with status 43 (§1985:IX.1.3.4 GRL2.5c). A use-ends-run
      *> test (kb/Work PB6888): the one critical status is shown inside
      *> the USE procedure, which ends the run unit with STOP RUN, so
      *> what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688810.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO F2501IX
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY. MOVE "ALPHA1" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           MOVE "K002" TO IX-KEY. MOVE "BRAVO2" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           MOVE "K003" TO IX-KEY. MOVE "CHARL3" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           READ IX-FILE AT END DISPLAY "EOF".
           READ IX-FILE AT END DISPLAY "EOF".
           DELETE IX-FILE RECORD.
           DISPLAY "DEL1 " WS-STAT.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ IX-FILE
                   AT END DISPLAY "EOF"
                          MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "REC " IX-REC
               END-READ
           END-PERFORM.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           READ IX-FILE AT END DISPLAY "EOF".
           DELETE IX-FILE RECORD.
           DISPLAY "DEL2 " WS-STAT.
           DELETE IX-FILE RECORD.
           EXIT PROGRAM.
       END PROGRAM PB688810.
      *>--- test
      *> id: g85_bf31_02
      *> rules: [1985-GR-IX.4.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:IX.4.3.4 GR4 - after a successful DELETE the record "has
      *> been logically removed from the file and can no longer be
      *> accessed" (indexed file, dynamic access). Keys AAA,BBB,CCC
      *> written; DELETE with XKEY=BBB (GR3: the record identified by
      *> the prime record key) -> NOT INVALID KEY, status 00. Then: a
      *> random READ of BBB takes INVALID KEY with status 23
      *> (§1985:IX.1.3.4: "An attempt is made to randomly access a
      *> record that does not exist in the file"); a second DELETE of
      *> BBB takes INVALID KEY (GR3); CCC still reads; a sequential
      *> pass after CLOSE/OPEN INPUT returns AAA, CCC, then AT END.
      *> Each leg fails if the record survives anywhere, the wrong one
      *> goes, or the delete does not persist past CLOSE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3102.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XFILE ASSIGN TO "g85bf3102.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XKEY
               FILE STATUS IS XST.
       DATA DIVISION.
       FILE SECTION.
       FD  XFILE.
       01  XREC.
           05  XKEY  PIC X(3).
           05  XDATA PIC X(5).
       WORKING-STORAGE SECTION.
       77  XST  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XFILE.
           MOVE "AAA" TO XKEY.
           MOVE "DATA1" TO XDATA.
           WRITE XREC INVALID KEY DISPLAY "WRITE1 FAIL".
           MOVE "BBB" TO XKEY.
           MOVE "DATA2" TO XDATA.
           WRITE XREC INVALID KEY DISPLAY "WRITE2 FAIL".
           MOVE "CCC" TO XKEY.
           MOVE "DATA3" TO XDATA.
           WRITE XREC INVALID KEY DISPLAY "WRITE3 FAIL".
           CLOSE XFILE.
           OPEN I-O XFILE.
           MOVE "BBB" TO XKEY.
           DELETE XFILE RECORD
               INVALID KEY DISPLAY "DELB INVALID"
               NOT INVALID KEY DISPLAY "DELB OK"
           END-DELETE.
           DISPLAY "DELB ST=" XST.
           MOVE "BBB" TO XKEY.
           READ XFILE
               INVALID KEY DISPLAY "READB INVALID"
               NOT INVALID KEY DISPLAY "READB FOUND " XDATA
           END-READ.
           DISPLAY "READB ST=" XST.
           MOVE "BBB" TO XKEY.
           DELETE XFILE RECORD
               INVALID KEY DISPLAY "DELB AGAIN INVALID"
               NOT INVALID KEY DISPLAY "DELB AGAIN OK"
           END-DELETE.
           MOVE "CCC" TO XKEY.
           READ XFILE
               INVALID KEY DISPLAY "READC INVALID"
               NOT INVALID KEY DISPLAY "READC FOUND " XDATA
           END-READ.
           CLOSE XFILE.
           OPEN INPUT XFILE.
           PERFORM 3 TIMES
               READ XFILE NEXT RECORD
                   AT END DISPLAY "SEQ END"
                   NOT AT END DISPLAY "SEQ " XKEY " " XDATA
               END-READ
           END-PERFORM.
           CLOSE XFILE.
           EXIT PROGRAM.
       END PROGRAM G85BF3102.
      *>--- test
      *> id: g85_f23_04
      *> rules: [1985-GR-IX.4.3.4-7]
      *> accept: [85]
      *>---
      *> §1985:IX.4.3.4 GR7 - DELETE updates the I-O status of an
      *> indexed file: FS is set to 99 before each DELETE and must read
      *> 00 after the removal of key 0002 and 23 after a DELETE of key
      *> 0002 again and of key 0009, which no record has
      *> (§1985:IX.1.3.4; §1985:IX.4.3.4 GR3). Fails if FS keeps 99 or
      *> takes another value; the re-read shows record 0001 survives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2304.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO F2304IDX
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IDX-KEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IDX-REC.
           05  IDX-KEY  PIC X(4).
           05  IDX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE.
           MOVE "0001" TO IDX-KEY.
           MOVE "ONE" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE "0002" TO IDX-KEY.
           MOVE "TWO" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "W2 INVALID".
           CLOSE IDX-FILE.
           OPEN I-O IDX-FILE.
           MOVE "0002" TO IDX-KEY.
           MOVE "99" TO FS.
           DELETE IDX-FILE RECORD
               INVALID KEY DISPLAY "D2 INVALID"
               NOT INVALID KEY DISPLAY "D2 DELETED"
           END-DELETE.
           DISPLAY "D2 " FS.
           MOVE "0002" TO IDX-KEY.
           MOVE "99" TO FS.
           DELETE IDX-FILE RECORD
               INVALID KEY DISPLAY "D2 AGAIN INVALID"
           END-DELETE.
           DISPLAY "D2 AGAIN " FS.
           MOVE "0009" TO IDX-KEY.
           MOVE "99" TO FS.
           DELETE IDX-FILE RECORD
               INVALID KEY DISPLAY "D9 INVALID"
           END-DELETE.
           DISPLAY "D9 " FS.
           MOVE "0001" TO IDX-KEY.
           READ IDX-FILE INVALID KEY DISPLAY "R1 INVALID".
           DISPLAY "R1 " FS " " IDX-DATA "|".
           CLOSE IDX-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F2304.
      *>--- test
      *> id: g85_f21_04
      *> rules: [1985-GR-IX.4.3.4-9]
      *> accept: [85]
      *>---
      *> §1985:IX.4.3.4 GR9 - "The END-DELETE phrase delimits the scope
      *> of the DELETE statement": an indexed file in random access
      *> mode. In each IF the DISPLAY after END-DELETE is outside the
      *> DELETE. Leg 1 deletes the record with prime key K2
      *> successfully; without the delimiting its DISPLAY would belong
      *> to INVALID KEY and not run. Leg 2 deletes K2 again, which no
      *> longer exists, so the invalid key condition exists (GR3,
      *> status 23); without the delimiting its DISPLAY would belong to
      *> NOT INVALID KEY and not run. R2 and R3 show that only K2 was
      *> removed (GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2104.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "G85F2104.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IXF-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF
           LABEL RECORDS ARE STANDARD.
       01  IXF-REC.
           05  IXF-KEY  PIC X(2).
           05  IXF-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-FLAG PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IXF.
           MOVE "K1AAA" TO IXF-REC.
           WRITE IXF-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE "K2BBB" TO IXF-REC.
           WRITE IXF-REC INVALID KEY DISPLAY "W2 INVALID".
           MOVE "K3CCC" TO IXF-REC.
           WRITE IXF-REC INVALID KEY DISPLAY "W3 INVALID".
           CLOSE IXF.
           OPEN I-O IXF.
           MOVE "K2" TO IXF-KEY.
           IF WS-FLAG = 1
               DELETE IXF RECORD
                   INVALID KEY DISPLAY "D1 INVALID " WS-STAT
               END-DELETE
               DISPLAY "AFTER END-DELETE 1 " WS-STAT
           END-IF.
           MOVE "K2" TO IXF-KEY.
           IF WS-FLAG = 1
               DELETE IXF RECORD
                   INVALID KEY DISPLAY "D2 INVALID " WS-STAT
                   NOT INVALID KEY DISPLAY "D2 DELETED"
               END-DELETE
               DISPLAY "AFTER END-DELETE 2 " WS-STAT
           END-IF.
           MOVE "K2" TO IXF-KEY.
           READ IXF
               INVALID KEY DISPLAY "R2 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "R2 FOUND"
           END-READ.
           MOVE "K3" TO IXF-KEY.
           READ IXF
               INVALID KEY DISPLAY "R3 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "R3 " IXF-DATA
           END-READ.
           CLOSE IXF.
           EXIT PROGRAM.
       END PROGRAM G85F2104.
      *>--- test
      *> id: 1985-SR-IX_4_3_3-2
      *> rules: [1985-SR-IX.4.3.3-2]
      *> portable: unverified
      *>---
      *> §1985:IX.4.3.3 SR2 (THE DELETE STATEMENT). A refusal: the rule
      *> forbids line 26 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6826 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IDX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IDX-REC.
           05 IDX-KEY PIC X(4).
           05 IDX-DATA PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE.
           MOVE "0001" TO IDX-KEY.
           MOVE "DATA" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IDX-FILE.
           OPEN I-O IDX-FILE.
           MOVE "0001" TO IDX-KEY.
           DELETE IDX-FILE RECORD.
           CLOSE IDX-FILE.
           STOP RUN.
