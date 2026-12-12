      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_4_4_2
      *> rules: [1985-FMT-VIII.4.4.2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.2 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELOPN1"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
           SELECT QFILE ASSIGN TO "RELOPN2"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       FD  QFILE.
       01  QREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE QFILE.
           MOVE "AAAAA" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE 1 FAILED".
           MOVE "BBBBB" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE 2 FAILED".
           MOVE "QQQQQ" TO QREC.
           WRITE QREC INVALID KEY DISPLAY "WRITE 3 FAILED".
           CLOSE RFILE QFILE.
           OPEN I-O RFILE INPUT QFILE.
           DISPLAY "OPEN I-O " WS-STAT.
           READ RFILE AT END DISPLAY "EOF 1".
           MOVE "CCCCC" TO RREC.
           REWRITE RREC.
           READ QFILE AT END DISPLAY "EOF 2".
           DISPLAY QREC.
           CLOSE RFILE QFILE.
           OPEN EXTEND RFILE.
           MOVE "DDDDD" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE 4 FAILED".
           CLOSE RFILE.
           OPEN INPUT RFILE.
           PERFORM READ-PARA 4 TIMES.
           CLOSE RFILE.
           EXIT PROGRAM.
       READ-PARA.
           READ RFILE
               AT END DISPLAY "END"
               NOT AT END DISPLAY RREC
           END-READ.
       END PROGRAM RELOPEN.
      *>--- test
      *> id: 1985-GR-VIII_4_4_4-1
      *> rules: [1985-GR-VIII.4.4.4-1]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.4 GR1 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENTBL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "T1F1"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S1.
           SELECT OPTIONAL F2 ASSIGN TO "T1F2"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S2.
           SELECT OPTIONAL F3 ASSIGN TO "T1F3"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S3.
           SELECT OPTIONAL F4 ASSIGN TO "T1F4"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S4.
           SELECT F5 ASSIGN TO "T1F5"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S5.
           SELECT F6 ASSIGN TO "T1F6"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S6.
           SELECT F7 ASSIGN TO "T1F7"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S7.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       FD  F2
           LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(10).
       FD  F3
           LABEL RECORDS ARE STANDARD.
       01  R3 PIC X(10).
       FD  F4
           LABEL RECORDS ARE STANDARD.
       01  R4 PIC X(10).
       FD  F5
           LABEL RECORDS ARE STANDARD.
       01  R5 PIC X(10).
       FD  F6
           LABEL RECORDS ARE STANDARD.
       01  R6 PIC X(10).
       FD  F7
           LABEL RECORDS ARE STANDARD.
       01  R7 PIC X(10).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX VALUE "99".
       01  S2 PIC XX VALUE "99".
       01  S3 PIC XX VALUE "99".
       01  S4 PIC XX VALUE "99".
       01  S5 PIC XX VALUE "99".
       01  S6 PIC XX VALUE "99".
       01  S7 PIC XX VALUE "99".
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE5 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F5.
       USE5-P.
           DISPLAY "INPUT UNAVAILABLE " S5.
           OPEN I-O F6.
           DISPLAY "USE PROCEDURE OF F6 NOT EXECUTED".
           EXIT PROGRAM.
       USE6 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F6.
       USE6-P.
           DISPLAY "I-O UNAVAILABLE " S6.
           OPEN EXTEND F7.
           DISPLAY "USE PROCEDURE OF F7 NOT EXECUTED".
           EXIT PROGRAM.
       USE7 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F7.
       USE7-P.
           DISPLAY "EXTEND UNAVAILABLE " S7.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           DISPLAY "OUTPUT UNAVAILABLE " S1.
           MOVE "AAAAAAAAAA" TO R1.
           WRITE R1
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE F1.
           OPEN OUTPUT F1.
           DISPLAY "OUTPUT AVAILABLE " S1.
           CLOSE F1.
           OPEN INPUT F1.
           DISPLAY "INPUT AVAILABLE " S1.
           READ F1
               AT END DISPLAY "NO RECORDS".
           CLOSE F1.
           OPEN EXTEND F1.
           DISPLAY "EXTEND AVAILABLE " S1.
           MOVE "BBBBBBBBBB" TO R1.
           WRITE R1
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE F1.
           OPEN I-O F1.
           DISPLAY "I-O AVAILABLE " S1.
           READ F1
               AT END DISPLAY "NO RECORDS".
           DISPLAY R1.
           CLOSE F1.
           OPEN INPUT F2.
           DISPLAY "INPUT OPTIONAL UNAVAILABLE " S2.
           READ F2
               AT END DISPLAY "FIRST READ AT END " S2.
           CLOSE F2.
           OPEN I-O F3.
           DISPLAY "I-O OPTIONAL UNAVAILABLE " S3.
           CLOSE F3.
           OPEN I-O F3.
           DISPLAY "I-O OPTIONAL AVAILABLE " S3.
           READ F3
               AT END DISPLAY "CREATED WITH NO RECORDS".
           CLOSE F3.
           OPEN EXTEND F4.
           DISPLAY "EXTEND OPTIONAL UNAVAILABLE " S4.
           MOVE "CCCCCCCCCC" TO R4.
           WRITE R4
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE F4.
           OPEN EXTEND F4.
           DISPLAY "EXTEND OPTIONAL AVAILABLE " S4.
           CLOSE F4.
           OPEN INPUT F4.
           DISPLAY "INPUT OPTIONAL AVAILABLE " S4.
           READ F4
               AT END DISPLAY "NO RECORDS".
           DISPLAY R4.
           CLOSE F4.
           OPEN INPUT F5.
           DISPLAY "USE PROCEDURE OF F5 NOT EXECUTED".
           EXIT PROGRAM.
       END PROGRAM OPENTBL.
      *>--- test
      *> id: g85_bf24_11
      *> rules: [1985-GR-VIII.4.4.4-10]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.4 GR10 - "When files are opened with the INPUT
      *> or I-O phrase, the file position indicator is set to 1." A
      *> relative file holding records 1 REL001, 2 REL002 and
      *> 3 REL003; a sequential READ makes available the first record
      *> at or after position 1 and moves its relative record number
      *> into the RELATIVE KEY (§1985:VIII.4.5.4 GR14), so the number
      *> is printed outright.
      *>   OPEN INPUT, two READ NEXT: R1=0001 REL001, R2=0002 REL002.
      *>   CLOSE, OPEN INPUT: R3=0001 REL001 (reset, not resumed).
      *>   CLOSE, OPEN I-O: R4=0001 REL001.
      *> RK is set to 3 before each re-OPEN: the OPEN, not the
      *> RELATIVE KEY, sets the position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2411.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "g85bf2411.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  FR.
       01  R-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4).
       01  RK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FR.
           MOVE 1 TO RK.
           MOVE "REL001" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "W1-INVALID".
           MOVE 2 TO RK.
           MOVE "REL002" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "W2-INVALID".
           MOVE 3 TO RK.
           MOVE "REL003" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "W3-INVALID".
           CLOSE FR.
           OPEN INPUT FR.
           READ FR NEXT RECORD AT END DISPLAY "EOF-EARLY".
           MOVE RK TO RK-E
           DISPLAY "R1=" RK-E " " R-REC.
           READ FR NEXT RECORD AT END DISPLAY "EOF-EARLY".
           MOVE RK TO RK-E
           DISPLAY "R2=" RK-E " " R-REC.
           CLOSE FR.
           MOVE 3 TO RK.
           OPEN INPUT FR.
           READ FR NEXT RECORD AT END DISPLAY "EOF-EARLY".
           MOVE RK TO RK-E
           DISPLAY "R3=" RK-E " " R-REC.
           CLOSE FR.
           MOVE 3 TO RK.
           OPEN I-O FR.
           READ FR NEXT RECORD AT END DISPLAY "EOF-EARLY".
           MOVE RK TO RK-E
           DISPLAY "R4=" RK-E " " R-REC.
           CLOSE FR.
           EXIT PROGRAM.
       END PROGRAM G85BF2411.
      *>--- test
      *> id: g85_bf21_04
      *> rules: [1985-GR-VIII.4.4.4-11]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.4 GR11 - OPEN EXTEND positions a relative file
      *> immediately after its last logical record, the CURRENTLY
      *> EXISTING record with the highest relative record number.
      *> Records 1, 2 and 3 are written, record 3 is deleted, so the
      *> highest existing record is 2: the extend WRITEs must receive
      *> relative record numbers 3 and 4 (§1985:VIII.4.9.4 GR12 moves
      *> each number into the RELATIVE KEY item). An implementation that
      *> positions after the highest number ever written gives 4 and 5;
      *> one that positions at the start fails the readback.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2104.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-F ASSIGN TO "BF2104.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-RK
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-F.
       01  R-REC                PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-RK                PIC 9(4) VALUE 0.
       01  WS-FS                PIC XX.
       01  WS-EOF               PIC X VALUE "N".
       01  WS-RK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-F.
           MOVE "ONE" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE "TWO" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "W2 INVALID".
           MOVE "THREE" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "W3 INVALID".
           CLOSE REL-F.
           OPEN I-O REL-F.
           READ REL-F AT END DISPLAY "R1 END".
           READ REL-F AT END DISPLAY "R2 END".
           READ REL-F AT END DISPLAY "R3 END".
           MOVE WS-RK TO WS-RK-E
           DISPLAY "DELETE " WS-RK-E " [" R-REC "]".
           DELETE REL-F.
           DISPLAY "DELETE STATUS " WS-FS.
           CLOSE REL-F.
           OPEN EXTEND REL-F.
           DISPLAY "EXTEND STATUS " WS-FS.
           MOVE "NEW-A" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "WA INVALID".
           MOVE WS-RK TO WS-RK-E
           DISPLAY "WRITE NEW-A AT " WS-RK-E.
           MOVE "NEW-B" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "WB INVALID".
           MOVE WS-RK TO WS-RK-E
           DISPLAY "WRITE NEW-B AT " WS-RK-E.
           CLOSE REL-F.
           OPEN INPUT REL-F.
           PERFORM READ-F UNTIL WS-EOF = "Y".
           CLOSE REL-F.
           EXIT PROGRAM.
       READ-F.
           READ REL-F
               AT END
                   MOVE "Y" TO WS-EOF
                   DISPLAY "END"
               NOT AT END
                   MOVE WS-RK TO WS-RK-E
                   DISPLAY "REC " WS-RK-E " [" R-REC "]"
           END-READ.
       END PROGRAM G85BF2104.
      *>--- test
      *> id: 1985-GR-VIII_4_4_4-12
      *> rules: [1985-GR-VIII.4.4.4-12]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.4 GR12 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO DISK1
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE "REC1" TO RREC.
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED".
           MOVE "REC2" TO RREC.
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE RFILE.
           OPEN EXTEND RFILE.
           MOVE "REC3" TO RREC.
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE RFILE.
           OPEN INPUT RFILE.
           PERFORM READ-PARA UNTIL EOF-FLAG = "Y".
           CLOSE RFILE.
           EXIT PROGRAM.
       READ-PARA.
           READ RFILE NEXT RECORD AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N" DISPLAY RREC.
       END PROGRAM EXTREL.
      *>--- test
      *> id: g85_f19_03
      *> rules: [1985-GR-VIII.4.4.4-13, 1985-GR-VIII.4.4.4-15, 1985-GR-VIII.4.4.4-17]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.4 GR13 - OPEN I-O places the relative file RI
      *> in the open mode for both input and output: in dynamic access
      *> it WRITEs records 3 and 1, READs record 3 at random and
      *> REWRITEs it; a later OPEN INPUT reads R1 then R4 in relative
      *> record number order.
      *> §1985:VIII.4.4.4 GR15 - RE and RI are OPTIONAL and absent:
      *> OPEN EXTEND RE and OPEN I-O RI each create the file (status
      *> 05, §1985:VIII.1.3.4) as if by OPEN OUTPUT then CLOSE, so the
      *> first READ NEXT on RI meets the end of an empty file (10).
      *> RO: OPEN OUTPUT re-creates a file that held O1 and the file
      *> "contains no data records" (the next READ is at end).
      *> §1985:VIII.4.4.4 GR17 - OPEN EXTEND RE I-O RI and OPEN INPUT
      *> RE RI give each file its own mode and status, as separate
      *> OPENs would; OPEN INPUT RX RY on two absent non-optional
      *> files fails RX FIRST (status 35), so RX's USE procedure, which
      *> ends the run, is the only one entered. A reversed order would
      *> print USE RY instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1903.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL RE ASSIGN TO "F1903E"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RE-S.
           SELECT OPTIONAL RI ASSIGN TO "F1903I"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RI-K
               FILE STATUS IS RI-S.
           SELECT RO ASSIGN TO "F1903O"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RO-S.
           SELECT RX ASSIGN TO "F1903X"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RX-S.
           SELECT RY ASSIGN TO "F1903Y"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RY-S.
       DATA DIVISION.
       FILE SECTION.
       FD  RE
           LABEL RECORDS ARE STANDARD.
       01  RE-R PIC X(2).
       FD  RI
           LABEL RECORDS ARE STANDARD.
       01  RI-R PIC X(2).
       FD  RO
           LABEL RECORDS ARE STANDARD.
       01  RO-R PIC X(2).
       FD  RX
           LABEL RECORDS ARE STANDARD.
       01  RX-R PIC X(2).
       FD  RY
           LABEL RECORDS ARE STANDARD.
       01  RY-R PIC X(2).
       WORKING-STORAGE SECTION.
       01  RI-K PIC 9(4) VALUE 0.
       01  RE-S PIC XX VALUE "99".
       01  RI-S PIC XX VALUE "99".
       01  RO-S PIC XX VALUE "99".
       01  RX-S PIC XX VALUE "99".
       01  RY-S PIC XX VALUE "99".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RX-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RX.
       RX-ERR-P.
           DISPLAY "USE RX " RX-S.
           EXIT PROGRAM.
       RY-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RY.
       RY-ERR-P.
           DISPLAY "USE RY " RY-S.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN EXTEND RE I-O RI.
           DISPLAY "OPEN EXTEND I-O " RE-S " " RI-S.
           MOVE "E1" TO RE-R.
           WRITE RE-R INVALID KEY DISPLAY "RE WRITE INVALID".
           READ RI NEXT RECORD AT END DISPLAY "RI AT END " RI-S.
           MOVE 3 TO RI-K.
           MOVE "R3" TO RI-R.
           WRITE RI-R INVALID KEY DISPLAY "RI WRITE 3 INVALID".
           MOVE 1 TO RI-K.
           MOVE "R1" TO RI-R.
           WRITE RI-R INVALID KEY DISPLAY "RI WRITE 1 INVALID".
           MOVE 3 TO RI-K.
           MOVE SPACES TO RI-R.
           READ RI INVALID KEY DISPLAY "RI READ 3 INVALID".
           DISPLAY "RI READ " RI-R " " RI-S.
           MOVE "R4" TO RI-R.
           REWRITE RI-R INVALID KEY DISPLAY "RI REWRITE INVALID".
           DISPLAY "RI REWRITE " RI-S.
           CLOSE RE RI.
           OPEN INPUT RE RI.
           DISPLAY "OPEN INPUT " RE-S " " RI-S.
           READ RE AT END DISPLAY "RE AT END".
           DISPLAY "RE " RE-R.
           READ RE AT END DISPLAY "RE AT END " RE-S.
           READ RI NEXT RECORD AT END DISPLAY "RI AT END".
           DISPLAY "RI " RI-R.
           READ RI NEXT RECORD AT END DISPLAY "RI AT END".
           DISPLAY "RI " RI-R.
           READ RI NEXT RECORD AT END DISPLAY "RI AT END " RI-S.
           CLOSE RE RI.
           OPEN OUTPUT RO.
           DISPLAY "RO OUTPUT " RO-S.
           MOVE "O1" TO RO-R.
           WRITE RO-R INVALID KEY DISPLAY "RO WRITE INVALID".
           CLOSE RO.
           OPEN OUTPUT RO.
           DISPLAY "RO OUTPUT " RO-S.
           CLOSE RO.
           OPEN INPUT RO.
           DISPLAY "RO INPUT " RO-S.
           READ RO AT END DISPLAY "RO AT END " RO-S.
           CLOSE RO.
           OPEN INPUT RX RY.
           DISPLAY "NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM G85F1903.
      *>--- test
      *> id: 1985-GR-VIII_4_4_4-14
      *> rules: [1985-GR-VIII.4.4.4-14]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.4 GR14 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RELIO.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT REL-FILE ASSIGN TO RELDISK
000700         ORGANIZATION IS RELATIVE
000800         ACCESS MODE IS SEQUENTIAL
000900         FILE STATUS IS WS-STAT.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  REL-FILE
001300     LABEL RECORDS ARE STANDARD.
001400 01  REL-REC PIC X(10).
001500 WORKING-STORAGE SECTION.
001600 01  WS-STAT PIC XX.
001700 PROCEDURE DIVISION.
001800 MAIN-PARA.
001900     OPEN OUTPUT REL-FILE.
002000     MOVE "LABELTEST1" TO REL-REC.
002100     WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED".
002200     CLOSE REL-FILE.
002300     OPEN I-O REL-FILE.
002400     DISPLAY "OPEN I-O " WS-STAT.
002500     MOVE SPACES TO REL-REC.
002600     READ REL-FILE AT END DISPLAY "EOF".
002700     DISPLAY REL-REC.
002800     CLOSE REL-FILE.
002900     EXIT PROGRAM.
       END PROGRAM RELIO.
