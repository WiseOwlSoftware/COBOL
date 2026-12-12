      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_4_7_2
      *> rules: [1985-FMT-VIII.4.7.2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.7.2 (THE START STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. STRT85.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT REL-FILE ASSIGN TO "RELFILE"
000700         ORGANIZATION IS RELATIVE
000800         ACCESS MODE IS DYNAMIC
000900         RELATIVE KEY IS REL-KEY.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  REL-FILE
001300     LABEL RECORDS ARE STANDARD.
001400 01  REL-REC PIC X(4).
001500 WORKING-STORAGE SECTION.
001600 01  REL-KEY PIC 9(4).
001700 PROCEDURE DIVISION.
001800 MAIN-PARA.
001900     OPEN OUTPUT REL-FILE
002000     MOVE 1 TO REL-KEY
002100     MOVE "REC1" TO REL-REC
002200     WRITE REL-REC INVALID KEY DISPLAY "W1 FAIL" END-WRITE
002300     MOVE 2 TO REL-KEY
002400     MOVE "REC2" TO REL-REC
002500     WRITE REL-REC INVALID KEY DISPLAY "W2 FAIL" END-WRITE
002600     MOVE 3 TO REL-KEY
002700     MOVE "REC3" TO REL-REC
002800     WRITE REL-REC INVALID KEY DISPLAY "W3 FAIL" END-WRITE
002900     CLOSE REL-FILE
003000     OPEN INPUT REL-FILE
003100     MOVE 2 TO REL-KEY
003200     START REL-FILE KEY IS >= REL-KEY
003300         INVALID KEY DISPLAY "START FAIL"
003400         NOT INVALID KEY DISPLAY "START OK"
003500     END-START
003600     READ REL-FILE NEXT RECORD
003700         AT END DISPLAY "EOF"
003800         NOT AT END DISPLAY REL-REC
003900     END-READ
004000     MOVE 9 TO REL-KEY
004100     START REL-FILE KEY IS GREATER THAN REL-KEY
004200         INVALID KEY DISPLAY "NO KEY"
004300         NOT INVALID KEY DISPLAY "BAD"
004400     END-START
004500     CLOSE REL-FILE
004600     EXIT PROGRAM.
       END PROGRAM STRT85.
      *>--- test
      *> id: g85_bf26_04
      *> rules: [1985-GR-VIII.4.7.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.7.4 GR1 - START requires the relative file open
      *> in the input or I-O mode. Open INPUT (S-IN) and open I-O
      *> (S-IO) it succeeds with 00 and positions the file for READ
      *> NEXT; open OUTPUT (S-OUT) and not open (S-CLOSED) it fails
      *> with 47 (§1985:VIII.1.3.4, I-O Status = 47, "READ or START
      *> statement is attempted on a file not open in the input or
      *> I-O mode") and the USE procedure runs. WiseOwl COBOL
      *> continues after the critical status (docs/conformance/3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2604.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "bf2604.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       REL-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-FILE.
       REL-ERR-1.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS EQUAL TO WS-KEY.
           DISPLAY "S-OUT " WS-STAT.
           MOVE 1 TO WS-KEY.
           MOVE "REC-01" TO REL-REC.
           WRITE REL-REC.
           MOVE 2 TO WS-KEY.
           MOVE "REC-02" TO REL-REC.
           WRITE REL-REC.
           MOVE 3 TO WS-KEY.
           MOVE "REC-03" TO REL-REC.
           WRITE REL-REC.
           CLOSE REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS EQUAL TO WS-KEY.
           DISPLAY "S-CLOSED " WS-STAT.
           OPEN INPUT REL-FILE.
           MOVE 2 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS NOT LESS THAN WS-KEY.
           DISPLAY "S-IN " WS-STAT.
           READ REL-FILE NEXT RECORD.
           DISPLAY "NEXT " REL-REC.
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 3 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS EQUAL TO WS-KEY.
           DISPLAY "S-IO " WS-STAT.
           READ REL-FILE NEXT RECORD.
           DISPLAY "NEXT " REL-REC.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF2604.
