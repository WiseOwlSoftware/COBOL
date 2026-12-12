      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_4_9_4-1-use-85
      *> rules: [1985-GR-IX.4.9.4-1]
      *> accept: [85]
      *>---
      *> §1985:IX.4.9.4 GR1: "must be open in the output, I-O, or
      *> extend mode at the time of the execution of this statement." A
      *> WRITE succeeds in the output, I-O and extend modes; one on a
      *> file open for input ends with status 48 (§1985:IX.1.3.4
      *> GRL2.5g). A use-ends-run test (kb/Work PB6888): the one
      *> critical status is shown inside the USE procedure, which ends
      *> the run unit with STOP RUN, so what the implementor does after
      *> a critical status (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688825.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYN-FILE ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS D-KEY
               FILE STATUS IS D-STAT.
           SELECT SEQ-FILE ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS S-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  DYN-FILE
           LABEL RECORDS ARE STANDARD.
       01  D-REC.
           05  D-KEY  PIC X(4).
           05  D-DATA PIC X(10).
       FD  SEQ-FILE
           LABEL RECORDS ARE STANDARD.
       01  S-REC.
           05  S-KEY  PIC X(4).
           05  S-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  D-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON DYN-FILE.
       ERR-PARA.
           DISPLAY "USE " D-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT DYN-FILE.
           MOVE "0002" TO D-KEY.
           MOVE "OUTPUT" TO D-DATA.
           WRITE D-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "OUTPUT OK"
           END-WRITE.
           CLOSE DYN-FILE.
           OPEN I-O DYN-FILE.
           MOVE "0001" TO D-KEY.
           MOVE "I-O" TO D-DATA.
           WRITE D-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "I-O OK"
           END-WRITE.
           CLOSE DYN-FILE.
           OPEN EXTEND SEQ-FILE.
           MOVE "0003" TO S-KEY.
           MOVE "EXTEND" TO S-DATA.
           WRITE S-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "EXTEND OK"
           END-WRITE.
           CLOSE SEQ-FILE.
           OPEN INPUT DYN-FILE.
           MOVE "0004" TO D-KEY.
           MOVE "INPUT" TO D-DATA.
           WRITE D-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "WRITTEN"
           END-WRITE.
           EXIT PROGRAM.
       END PROGRAM PB688825.
      *>--- test
      *> id: 1985-GR-IX_4_9_4-10
      *> rules: [1985-GR-IX.4.9.4-10]
      *> accept: [85]
      *>---
      *> §1985:IX.4.9.4 GR10 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ENDWRT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IDX-FILE ASSIGN TO IDXFILE
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS RANDOM
000900         RECORD KEY IS IDX-KEY.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  IDX-FILE
001300     LABEL RECORDS ARE STANDARD.
001400 01  IDX-REC.
001500     05 IDX-KEY  PIC X(4).
001600     05 IDX-DATA PIC X(10).
001700 PROCEDURE DIVISION.
001800 MAIN-PARA.
001900     OPEN OUTPUT IDX-FILE.
002000     MOVE "0001" TO IDX-KEY.
002100     MOVE "FIRST" TO IDX-DATA.
002200     WRITE IDX-REC
002300         INVALID KEY DISPLAY "INVALID 1"
002400     END-WRITE
002500     DISPLAY "NEXT 1".
002600     MOVE "0001" TO IDX-KEY.
002700     MOVE "SECOND" TO IDX-DATA.
002800     WRITE IDX-REC
002900         INVALID KEY DISPLAY "INVALID 2"
003000     END-WRITE
003100     DISPLAY "NEXT 2".
003200     CLOSE IDX-FILE.
003300     EXIT PROGRAM.
       END PROGRAM ENDWRT.
      *>--- test
      *> id: g85_bf02_07
      *> rules: [1985-GR-IX.4.9.4-10]
      *> accept: [85]
      *>---
      *> §1985:IX.4.9.4 GR10 - END-WRITE ends an indexed-file WRITE: the
      *> DISPLAY after it runs after NOT INVALID KEY ran (A) and after
      *> INVALID KEY ran (B, a duplicate prime record key:
      *> §1985:IX.4.9.4 GR17b), and inside an IF the statement after
      *> END-WRITE belongs to the IF and ELSE pairs with the IF (C).
      *> Without the scope end, B-AFTER would be part of the INVALID KEY
      *> imperative and C-IN-IF part of it too; a missing line fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0207.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WR-FILE ASSIGN TO BF02IDX
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS WR-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  WR-FILE
           LABEL RECORDS ARE STANDARD.
       01  WR-REC.
           05  WR-KEY   PIC X(4).
           05  WR-DATA  PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-FLAG  PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WR-FILE.
           MOVE "0001" TO WR-KEY.
           MOVE "FIRST" TO WR-DATA.
           WRITE WR-REC
               INVALID KEY DISPLAY "A-INVALID"
               NOT INVALID KEY DISPLAY "A-WRITTEN"
           END-WRITE
           DISPLAY "A-AFTER".
           MOVE "AGAIN" TO WR-DATA.
           WRITE WR-REC
               INVALID KEY DISPLAY "B-INVALID"
               NOT INVALID KEY DISPLAY "B-WRITTEN"
           END-WRITE
           DISPLAY "B-AFTER".
           MOVE "0002" TO WR-KEY.
           MOVE "SECOND" TO WR-DATA.
           IF WS-FLAG = "Y"
               WRITE WR-REC
                   INVALID KEY DISPLAY "C-INVALID"
               END-WRITE
               DISPLAY "C-IN-IF"
           ELSE
               DISPLAY "C-ELSE"
           END-IF
           DISPLAY "C-END".
           CLOSE WR-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF0207.
      *>--- test
      *> id: g85_f25_05
      *> rules: [1985-GR-IX.4.9.4-14]
      *> accept: [85]
      *>---
      *> §1985:IX.4.9.4 GR14 - in sequential access mode records are
      *> released in ascending prime key order: in OUTPUT, K001 and
      *> K003 succeed, K002 (below K003) is refused with the invalid
      *> key condition (GR17a) and status 21 (§1985:IX.1.3.4, the
      *> ascending sequence requirement violated), and K004 then
      *> succeeds. In EXTEND (GR14's level-2 sentence) the first record
      *> must exceed the highest key in the file (K004): K002 is
      *> refused with 21, K005 and K006 succeed. The final listing
      *> shows only the released records. Fails if an out-of-order
      *> record is accepted or an in-order one refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2505.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO F2505IX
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
       01  WS-KEY  PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY WS-KEY.
           MOVE "VAL001" TO IX-DATA.
           WRITE IX-REC
               INVALID KEY DISPLAY "W " WS-KEY " IK " WS-STAT
               NOT INVALID KEY DISPLAY "W " WS-KEY " OK " WS-STAT
           END-WRITE.
           MOVE "K003" TO IX-KEY WS-KEY.
           MOVE "VAL003" TO IX-DATA.
           WRITE IX-REC
               INVALID KEY DISPLAY "W " WS-KEY " IK " WS-STAT
               NOT INVALID KEY DISPLAY "W " WS-KEY " OK " WS-STAT
           END-WRITE.
           MOVE "K002" TO IX-KEY WS-KEY.
           MOVE "VAL002" TO IX-DATA.
           WRITE IX-REC
               INVALID KEY DISPLAY "W " WS-KEY " IK " WS-STAT
               NOT INVALID KEY DISPLAY "W " WS-KEY " OK " WS-STAT
           END-WRITE.
           MOVE "K004" TO IX-KEY WS-KEY.
           MOVE "VAL004" TO IX-DATA.
           WRITE IX-REC
               INVALID KEY DISPLAY "W " WS-KEY " IK " WS-STAT
               NOT INVALID KEY DISPLAY "W " WS-KEY " OK " WS-STAT
           END-WRITE.
           CLOSE IX-FILE.
           OPEN EXTEND IX-FILE.
           MOVE "K002" TO IX-KEY WS-KEY.
           MOVE "VAL002" TO IX-DATA.
           WRITE IX-REC
               INVALID KEY DISPLAY "E " WS-KEY " IK " WS-STAT
               NOT INVALID KEY DISPLAY "E " WS-KEY " OK " WS-STAT
           END-WRITE.
           MOVE "K005" TO IX-KEY WS-KEY.
           MOVE "VAL005" TO IX-DATA.
           WRITE IX-REC
               INVALID KEY DISPLAY "E " WS-KEY " IK " WS-STAT
               NOT INVALID KEY DISPLAY "E " WS-KEY " OK " WS-STAT
           END-WRITE.
           MOVE "K006" TO IX-KEY WS-KEY.
           MOVE "VAL006" TO IX-DATA.
           WRITE IX-REC
               INVALID KEY DISPLAY "E " WS-KEY " IK " WS-STAT
               NOT INVALID KEY DISPLAY "E " WS-KEY " OK " WS-STAT
           END-WRITE.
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
       END PROGRAM G85F2505.
      *>--- test
      *> id: g85_f16_08
      *> rules: [1985-GR-IX.4.9.4-17, 1985-GR-IX.4.9.4-18]
      *> accept: [85]
      *>---
      *> §1985:IX.4.9.4 GR17 - the invalid key condition of WRITE:
      *>  SQ21  a. sequential access, open OUTPUT, A001 is not greater
      *>        than the previous key A002 (21);
      *>  EX21  a. the same in the extend mode: A001 is not greater
      *>        than A002 (21), while A003 then succeeds;
      *>  D22PO b. open OUTPUT, the prime key K001 already exists (22);
      *>  D22PI b. the same with the file open I-O (22);
      *>  D22AO c. open OUTPUT, the alternate key X001 (no DUPLICATES)
      *>        already exists (22);
      *>  D22AI c. the same with the file open I-O (22).
      *>  Item d (the externally defined boundary) is the host's file
      *>  size; a run that reaches it is not made here.
      *> §1985:IX.4.9.4 GR18 - each of those WRITEs is unsuccessful
      *> (CHK: only A002, A003 and K001X001 are in the files), the
      *> record area keeps what the program put there (AREA lines),
      *> the I-O status shows the cause, and control goes by the
      *> invalid key rules: with INVALID KEY that branch runs (IK)
      *> and the USE procedure does not (§1985:IX.1.3.5 GR2); NOPH
      *> has no INVALID KEY phrase (§1985:IX.1.3.5 GR3), so
      *> the USE procedure runs (USE 22) and
      *> control returns to the next statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1608.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "g85f1608s.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS SQ-KEY
               FILE STATUS IS FS.
           SELECT DYNF ASSIGN TO "g85f1608d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS DY-KEY
               ALTERNATE RECORD KEY IS DY-ALT
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF
           LABEL RECORDS ARE STANDARD.
       01  SQREC.
           05 SQ-KEY           PIC X(4).
           05 SQ-DATA          PIC X(6).
       FD  DYNF
           LABEL RECORDS ARE STANDARD.
       01  DYREC.
           05 DY-KEY           PIC X(4).
           05 DY-ALT           PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS                  PIC XX.
       01  FS2                 PIC XX.
       01  BR                  PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-DY SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON DYNF.
       D-DY-P.
           DISPLAY "USE " FS2.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       M-SEQ.
           OPEN OUTPUT SQF.
           MOVE "A002TWO" TO SQREC.
           PERFORM W-SQ.
           DISPLAY "W1 " FS " " BR.
           MOVE "A001ONE" TO SQREC.
           PERFORM W-SQ.
           DISPLAY "SQ21 " FS " " BR.
           DISPLAY "AREA " SQREC.
           CLOSE SQF.
           OPEN EXTEND SQF.
           DISPLAY "OPEN-EXT " FS.
           MOVE "A001EXT" TO SQREC.
           PERFORM W-SQ.
           DISPLAY "EX21 " FS " " BR.
           DISPLAY "AREA " SQREC.
           MOVE "A003THREE" TO SQREC.
           PERFORM W-SQ.
           DISPLAY "W2 " FS " " BR.
           CLOSE SQF.
       M-DYN.
           OPEN OUTPUT DYNF.
           MOVE "K001X001" TO DYREC.
           PERFORM W-DY.
           DISPLAY "W3 " FS2 " " BR.
           MOVE "K001X002" TO DYREC.
           PERFORM W-DY.
           DISPLAY "D22PO " FS2 " " BR.
           DISPLAY "AREA " DYREC.
           MOVE "K002X001" TO DYREC.
           PERFORM W-DY.
           DISPLAY "D22AO " FS2 " " BR.
           DISPLAY "AREA " DYREC.
           CLOSE DYNF.
           OPEN I-O DYNF.
           MOVE "K001X009" TO DYREC.
           PERFORM W-DY.
           DISPLAY "D22PI " FS2 " " BR.
           MOVE "K003X001" TO DYREC.
           PERFORM W-DY.
           DISPLAY "D22AI " FS2 " " BR.
           MOVE "K001X008" TO DYREC.
           WRITE DYREC.
           DISPLAY "NOPH " FS2.
           DISPLAY "AREA " DYREC.
           CLOSE DYNF.
       M-CHK.
           OPEN INPUT SQF.
           PERFORM 3 TIMES
               READ SQF AT END DISPLAY "CHK AT END " FS
                   NOT AT END DISPLAY "CHK " SQREC
               END-READ
           END-PERFORM.
           CLOSE SQF.
           OPEN INPUT DYNF.
           PERFORM 2 TIMES
               READ DYNF NEXT RECORD
                   AT END DISPLAY "CHK AT END " FS2
                   NOT AT END DISPLAY "CHK " DYREC
               END-READ
           END-PERFORM.
           CLOSE DYNF.
           EXIT PROGRAM.
       W-SQ.
           MOVE "NO" TO BR.
           WRITE SQREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-WRITE.
       W-DY.
           MOVE "NO" TO BR.
           WRITE DYREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-WRITE.
       END PROGRAM G85F1608.
