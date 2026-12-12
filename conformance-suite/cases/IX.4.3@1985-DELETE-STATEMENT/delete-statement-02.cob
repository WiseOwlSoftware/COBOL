      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf30_04-use-85
      *> rules: [1985-GR-IX.4.3.4-1, 1985-GR-IX.4.3.4-3, 1985-GR-IX.4.3.4-5, 1985-GR-IX.4.3.4-6]
      *> accept: [85]
      *>---
      *> §1985:IX.4.3.4 GR1: "must be open in the I-O mode at the time
      *> of the execution of this statement" §1985:IX.4.3.4 GR3: "the
      *> mass storage control system (MSCS) logically removes from the
      *> file the record identified by the content of the prime record
      *> key data item" §1985:IX.4.3.4 GR6: "The file position
      *> indicator is not affected by the execution of a DELETE
      *> statement." DELETE removes the record the prime key names (not
      *> the alternate key), leaves the record area and the DEPENDING
      *> ON item as they were, leaves the file position indicator where
      *> it was, and finally a DELETE on a file open for input ends
      *> with status 49 (§1985:IX.1.3.4 GRL2.5h). A use-ends-run test
      *> (kb/Work PB6888): the one critical status is shown inside the
      *> USE procedure, which ends the run unit with STOP RUN, so what
      *> the implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688809.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "g85bf3004r.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT
               FILE STATUS IS RS.
           SELECT D ASSIGN TO "g85bf3004d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS D-KEY
               FILE STATUS IS DS.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 R-REC.
           05 R-PRE PIC X(2).
           05 R-KEY PIC X(3).
           05 R-ALT PIC X(3).
       FD D
           RECORD IS VARYING IN SIZE FROM 5 TO 8 CHARACTERS
               DEPENDING ON WL.
       01 D-REC.
           05 D-PRE PIC X(2).
           05 D-KEY PIC X(3).
           05 D-TAIL PIC X(3).
       WORKING-STORAGE SECTION.
       01 RS PIC XX.
       01 DS PIC XX.
       01 WL PIC 9(2).
       01  WL-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON R.
       R-ERR-PARA.
           DISPLAY "R49=" RS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT R.
           MOVE "aaK01A01" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "WR1-IK".
           MOVE "bbK02A02" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "WR2-IK".
           MOVE "ccK03A03" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "WR3-IK".
           CLOSE R.
      * GR3, random access: the prime key alone names the record.
           OPEN I-O R.
           MOVE "zzK02A03" TO R-REC.
           DELETE R RECORD
               INVALID KEY DISPLAY "RDEL-IK"
               NOT INVALID KEY DISPLAY "RDEL=" RS
           END-DELETE.
           MOVE "K02" TO R-KEY.
           READ R INVALID KEY DISPLAY "RK02=" RS.
           MOVE "K03" TO R-KEY.
           READ R INVALID KEY DISPLAY "RK03-IK".
           DISPLAY "RK03=" RS " " R-REC.
           MOVE "K09" TO R-KEY.
           DELETE R RECORD
               INVALID KEY DISPLAY "RIK09=" RS
               NOT INVALID KEY DISPLAY "RIK09-NOT-IK"
           END-DELETE.
           CLOSE R.
      * Dynamic access.
           OPEN OUTPUT D.
           MOVE 8 TO WL.
           MOVE "p1K01t01" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "WD1-IK".
           MOVE "p2K02t02" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "WD2-IK".
           MOVE "p3K03t03" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "WD3-IK".
           MOVE "p4K04t04" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "WD4-IK".
           MOVE "p5K05t05" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "WD5-IK".
           CLOSE D.
           OPEN I-O D.
           READ D NEXT AT END DISPLAY "DN1-ATEND".
           DISPLAY "DN1=" DS " " D-REC.
           READ D NEXT AT END DISPLAY "DN2-ATEND".
           DISPLAY "DN2=" DS " " D-REC.
      * Delete K01, behind the indicator (K02).
           MOVE "##K01###" TO D-REC.
           MOVE 6 TO WL.
           DELETE D RECORD INVALID KEY DISPLAY "DDEL1-IK".
           MOVE WL TO WL-E
           DISPLAY "DDEL1=" DS " " D-REC "] " WL-E.
           READ D NEXT AT END DISPLAY "DN3-ATEND".
           DISPLAY "DN3=" DS " " D-REC.
      * Delete K03, the record at the indicator.
           MOVE "@@K03@@@" TO D-REC.
           MOVE 7 TO WL.
           DELETE D RECORD INVALID KEY DISPLAY "DDEL3-IK".
           MOVE WL TO WL-E
           DISPLAY "DDEL3=" DS " " D-REC "] " WL-E.
           READ D NEXT AT END DISPLAY "DN4-ATEND".
           DISPLAY "DN4=" DS " " D-REC.
      * An absent key: the invalid key condition.
           MOVE "$$K00$$$" TO D-REC.
           MOVE 5 TO WL.
           DELETE D RECORD
               INVALID KEY DISPLAY "DIK0=" DS
               NOT INVALID KEY DISPLAY "DIK0-NOT-IK"
           END-DELETE.
           MOVE WL TO WL-E
           DISPLAY "DDEL0=" D-REC "] " WL-E.
           READ D NEXT AT END DISPLAY "DN5-ATEND".
           DISPLAY "DN5=" DS " " D-REC.
           READ D NEXT AT END DISPLAY "DEND=" DS.
           MOVE "K01" TO D-KEY.
           READ D INVALID KEY DISPLAY "DK01=" DS.
           MOVE "K03" TO D-KEY.
           READ D INVALID KEY DISPLAY "DK03=" DS.
           CLOSE D.
      * GR1: not open in the I-O mode.  The last I-O statement.
           OPEN INPUT R.
           MOVE "K01" TO R-KEY.
           DELETE R RECORD INVALID KEY DISPLAY "R49-IK".
           EXIT PROGRAM.
       END PROGRAM PB688809.
      *>--- test
      *> id: g85_f25_01
      *> rules: [1985-GR-IX.4.3.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.3.4 GR2 - sequential-access DELETE removes the
      *> record accessed by the immediately preceding successful READ
      *> (K002), and that record, not the one the prime key in the
      *> record area names: the program moves K003 into IX-KEY between
      *> the READ and the DELETE. Fails if K002 survives, K003 is
      *> removed, or DELETE is not 00. A second DELETE with no READ
      *> between breaks GR2's precondition: §1985:IX.1.3.4 status 43
      *> ('the last input-output statement executed for the file prior
      *> to the execution of a DELETE ... was not a successfully
      *> executed READ statement'); USE runs, no record is removed.
      *> Fails if 43 is not reported or a record disappears.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2501.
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
           MOVE "K003" TO IX-KEY.
           DELETE IX-FILE RECORD.
           DISPLAY "DEL1 " WS-STAT.
           DELETE IX-FILE RECORD.
           DISPLAY "DEL2 " WS-STAT.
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
           EXIT PROGRAM.
       END PROGRAM G85F2501.
