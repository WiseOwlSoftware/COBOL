      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-idx-prime-key-unique-unchanged-85
      *> rules: [1985-GR-IX.1.3.1-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IX.1.3.1 (cite.py: OK): "The prime record key of each record in the file must be unique"
      *> A duplicate prime key WRITE is an invalid key (22); a REWRITE whose prime
      *> key changed since the READ, sequential access, is invalid (21); file unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXPRI2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IDXPRI2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IKEY
               FILE STATUS IS WS-STAT.
           SELECT RFILE ASSIGN TO "IDXPRI2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS RKEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05  IKEY  PIC X(3).
           05  IDATA PIC X(5).
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC.
           05  RKEY  PIC X(3).
           05  RDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "K01" TO IKEY. MOVE "ONE  " TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "INVALID K01" END-WRITE.
           MOVE "K02" TO IKEY. MOVE "TWO  " TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "INVALID K02" END-WRITE.
           CLOSE IFILE.
           OPEN I-O RFILE.
           MOVE "K01" TO RKEY. MOVE "DUP  " TO RDATA.
           WRITE RREC
               INVALID KEY DISPLAY "DUPLICATE PRIME KEY " WS-STAT
               NOT INVALID KEY DISPLAY "WRITTEN " WS-STAT
           END-WRITE.
           CLOSE RFILE.
           OPEN I-O IFILE.
           READ IFILE AT END DISPLAY "EOF" END-READ.
           MOVE "K09" TO IKEY. MOVE "NINE " TO IDATA.
           REWRITE IREC
               INVALID KEY DISPLAY "KEY CHANGED " WS-STAT
               NOT INVALID KEY DISPLAY "REWRITTEN " WS-STAT
           END-REWRITE.
           CLOSE IFILE.
           OPEN INPUT IFILE.
           READ IFILE AT END DISPLAY "EOF" END-READ.
           DISPLAY "REC " IKEY " " IDATA.
           READ IFILE AT END DISPLAY "EOF" END-READ.
           DISPLAY "REC " IKEY " " IDATA.
           READ IFILE AT END DISPLAY "EOF " WS-STAT END-READ.
           CLOSE IFILE.
           EXIT PROGRAM.
       END PROGRAM IDXPRI2.
      *>--- test
      *> id: g85_bf18_06
      *> rules: [1985-GR-IX.1.3.4-1]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.4 GR1 - "Successful Completion. The input-output
      *> statement was successfully executed." Every OPEN, WRITE, CLOSE,
      *> READ, REWRITE, DELETE and START below on an indexed file
      *> succeeds. Each reports a Successful Completion value
      *> (§1985:IX.1.3.4 GRL2.1): 00 where no further information
      *> applies, and 02 where a duplicate key is detected - the WRITE
      *> of a record whose alternate key (WITH DUPLICATES) repeats one
      *> already in the file (item b 2), and a READ NEXT under that
      *> alternate key whose next record holds the same value (item
      *> b 1). By §1985:IX.1.3.4 no USE AFTER STANDARD EXCEPTION
      *> procedure runs for a Successful Completion condition, the 02s
      *> included: USE-COUNT stays 0. A last READ NEXT with no AT END
      *> phrase is the at end condition, which is not successful
      *> (§1985:IX.4.5.4 GR10c: the procedure runs once, so the 0 is
      *> not a procedure that never fires. Each leg fails on a wrong
      *> status, a wrong record, or a USE procedure run for a success.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1806.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "G85BF1806.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT WITH DUPLICATES
               FILE STATUS IS IX-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IX.
       01  IX-REC.
           05  IX-KEY PIC XX.
           05  IX-ALT PIC XX.
           05  IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01  IX-ST PIC XX.
       01  USE-COUNT PIC 9 VALUE 0.
       01  USE-COUNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX.
       IX-ERR-PARA.
           ADD 1 TO USE-COUNT.
           DISPLAY "USE RAN " IX-ST.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX.
           DISPLAY "OPEN-OUTPUT " IX-ST.
           MOVE "01XXAAAA" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W1 INVALID".
           DISPLAY "WRITE-1 " IX-ST.
           MOVE "02XXBBBB" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W2 INVALID".
           DISPLAY "WRITE-2 " IX-ST.
           MOVE "03YYCCCC" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W3 INVALID".
           DISPLAY "WRITE-3 " IX-ST.
           MOVE "04ZZDDDD" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W4 INVALID".
           DISPLAY "WRITE-4 " IX-ST.
           CLOSE IX.
           DISPLAY "CLOSE-1 " IX-ST.
           OPEN I-O IX.
           DISPLAY "OPEN-I-O " IX-ST.
           MOVE "03" TO IX-KEY.
           READ IX INVALID KEY DISPLAY "R3 INVALID".
           DISPLAY "READ-KEY " IX-ST " " IX-REC.
           MOVE "CCC3" TO IX-VAL.
           REWRITE IX-REC INVALID KEY DISPLAY "RW INVALID".
           DISPLAY "REWRITE " IX-ST.
           MOVE "04" TO IX-KEY.
           DELETE IX INVALID KEY DISPLAY "DEL INVALID".
           DISPLAY "DELETE " IX-ST.
           MOVE "XX" TO IX-ALT.
           START IX KEY IS EQUAL TO IX-ALT
               INVALID KEY DISPLAY "START INVALID".
           DISPLAY "START " IX-ST.
           READ IX NEXT RECORD AT END DISPLAY "N1 AT END".
           DISPLAY "NEXT-1 " IX-ST " " IX-REC.
           READ IX NEXT RECORD AT END DISPLAY "N2 AT END".
           DISPLAY "NEXT-2 " IX-ST " " IX-REC.
           READ IX NEXT RECORD AT END DISPLAY "N3 AT END".
           DISPLAY "NEXT-3 " IX-ST " " IX-REC.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE-COUNT " USE-COUNT-E.
           READ IX NEXT RECORD.
           DISPLAY "NEXT-4 " IX-ST.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE-COUNT " USE-COUNT-E.
           CLOSE IX.
           DISPLAY "CLOSE-2 " IX-ST.
           EXIT PROGRAM.
       END PROGRAM G85BF1806.
      *>--- test
      *> id: g85_bf29_03
      *> rules: [1985-GR-IX.1.3.4-2]
      *> accept: [85]
      *>---
      * §1985:IX.1.3.4 GR2 - "At End. A sequential READ statement was
      * unsuccessfully executed as a result of an at end condition." An
      * indexed file of two records is read sequentially: the first two
      * READs succeed (NOT AT END, status 00); the third finds no next
      * logical record (§1985:IX.4.5.4 GR4, GR10), so it takes AT END, skips
      * NOT AT END, and the status is the at end class 10 (§1985:IX.1.3.4
      * GRL2.2 a). The leg fails if the third READ takes NOT AT END or sets
      * a status outside class 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2903.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "g85bf2903.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IX.
       01  IX-REC.
           05 IX-KEY  PIC X(2).
           05 IX-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX.
           MOVE "01ONE" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W1 INVALID " FS.
           MOVE "02TWO" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W2 INVALID " FS.
           CLOSE IX.
           OPEN INPUT IX.
           READ IX AT END DISPLAY "R1 AT END " FS
               NOT AT END DISPLAY "R1 READ " IX-REC " " FS.
           READ IX AT END DISPLAY "R2 AT END " FS
               NOT AT END DISPLAY "R2 READ " IX-REC " " FS.
           READ IX AT END DISPLAY "R3 AT END " FS
               NOT AT END DISPLAY "R3 READ " IX-REC " " FS.
           IF FS (1:1) = "1"
               DISPLAY "R3 CLASS AT END"
           ELSE
               DISPLAY "R3 CLASS OTHER".
           CLOSE IX.
           EXIT PROGRAM.
       END PROGRAM G85BF2903.
      *>--- test
      *> id: g85_f16_04
      *> rules: [1985-GR-IX.1.3.4-3, 1985-GR-IX.1.3.4-L2.3]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.4 GR3 - the invalid key class: the statement is
      *> unsuccessful as a result of an invalid key condition, so every
      *> leg below must show status key 1 = 2 and take the INVALID
      *> KEY branch (BR = IK).
      *> §1985:IX.1.3.4 GRL2.3 - its values, one leg per case:
      *>  S21W  a. ascending sequence violated: sequential access,
      *>        open OUTPUT, A001 written after A002 - 21.
      *>  S21R  a. the prime key changed between a successful READ and
      *>        the next REWRITE - 21.
      *>  D22P  b.1) WRITE of a duplicate prime key - 22.
      *>  D22A  b.2) WRITE of a duplicate alternate key, no DUPLICATES
      *>        phrase - 22.
      *>  D23R  c.1) random READ of a record not in the file - 23.
      *>  O23R  c.2) random READ of an optional input file that is not
      *>  O23S  present, and START of it - 23 (its OPEN gives 05).
      *> Item d (24, the externally defined boundary) is the host's
      *> file size; a run that reaches it is not made here.
      *> A leg fails if the statement succeeds, if another value or
      *> class is set, or if NOT INVALID KEY runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1604.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "g85f1604s.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS SQ-KEY
               FILE STATUS IS FS.
           SELECT DYNF ASSIGN TO "g85f1604d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS DY-KEY
               ALTERNATE RECORD KEY IS DY-ALT
               FILE STATUS IS FS.
           SELECT OPTIONAL OPTF ASSIGN TO "g85f1604o.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS OP-KEY
               FILE STATUS IS FS.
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
       FD  OPTF
           LABEL RECORDS ARE STANDARD.
       01  OPREC.
           05 OP-KEY           PIC X(4).
           05 OP-DATA          PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS.
           05 FS-1             PIC X.
           05 FS-2             PIC X.
       01  BR                  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-LOGIC SECTION.
       M-S21W.
           OPEN OUTPUT SQF.
           MOVE "A002" TO SQ-KEY.
           MOVE "TWO" TO SQ-DATA.
           MOVE "NO" TO BR.
           WRITE SQREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-WRITE.
           DISPLAY "W1 " FS " " BR.
           MOVE "A001" TO SQ-KEY.
           MOVE "ONE" TO SQ-DATA.
           MOVE "NO" TO BR.
           WRITE SQREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-WRITE.
           DISPLAY "S21W " FS " KEY1 " FS-1 " " BR.
           CLOSE SQF.
       M-S21R.
           OPEN I-O SQF.
           READ SQF AT END DISPLAY "UNEXPECTED AT END".
           DISPLAY "R1 " FS " " SQREC.
           MOVE "A009" TO SQ-KEY.
           MOVE "NO" TO BR.
           REWRITE SQREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-REWRITE.
           DISPLAY "S21R " FS " KEY1 " FS-1 " " BR.
           CLOSE SQF.
       M-D22.
           OPEN OUTPUT DYNF.
           MOVE "K001" TO DY-KEY.
           MOVE "X001" TO DY-ALT.
           MOVE "NO" TO BR.
           WRITE DYREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-WRITE.
           DISPLAY "W2 " FS " " BR.
           MOVE "X002" TO DY-ALT.
           MOVE "NO" TO BR.
           WRITE DYREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-WRITE.
           DISPLAY "D22P " FS " KEY1 " FS-1 " " BR.
           MOVE "K002" TO DY-KEY.
           MOVE "X001" TO DY-ALT.
           MOVE "NO" TO BR.
           WRITE DYREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-WRITE.
           DISPLAY "D22A " FS " KEY1 " FS-1 " " BR.
           CLOSE DYNF.
       M-D23.
           OPEN INPUT DYNF.
           MOVE "K009" TO DY-KEY.
           MOVE "NO" TO BR.
           READ DYNF INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-READ.
           DISPLAY "D23R " FS " KEY1 " FS-1 " " BR.
           CLOSE DYNF.
       M-O23.
           OPEN INPUT OPTF.
           DISPLAY "OPEN-OPT " FS.
           MOVE "P001" TO OP-KEY.
           MOVE "NO" TO BR.
           READ OPTF INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-READ.
           DISPLAY "O23R " FS " KEY1 " FS-1 " " BR.
           MOVE "NO" TO BR.
           START OPTF KEY IS EQUAL TO OP-KEY
               INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-START.
           DISPLAY "O23S " FS " KEY1 " FS-1 " " BR.
           CLOSE OPTF.
           EXIT PROGRAM.
       END PROGRAM G85F1604.
      *>--- test
      *> id: 1985-GR-IX_1_3_4-4
      *> rules: [1985-GR-IX.1.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.4 GR4 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERMERR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO NOFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY    PIC X(4).
           05 IX-DATA   PIC X(16).
       WORKING-STORAGE SECTION.
       01  WS-STATUS.
           05 WS-S1     PIC X.
           05 WS-S2     PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       IX-ERR-PARA.
           DISPLAY "USE PROCEDURE EXECUTED".
           DISPLAY "STATUS KEY 1 = " WS-S1.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN INPUT IX-FILE.
           DISPLAY "NO PERMANENT ERROR".
           EXIT PROGRAM.
       END PROGRAM PERMERR.
      *>--- test
      *> id: g85_f15_03
      *> rules: [1985-GR-IX.1.3.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.1.3.4 GR4 - permanent error: any specified exception
      *> procedures are executed. Legs: (a) CLOSE WITH LOCK then OPEN
      *> INPUT fails with the permanent-error status 38 and the USE
      *> procedure runs; (b) OPEN INPUT of a non-optional file that is
      *> not present fails with 35 and the USE procedure runs. Each OPEN
      *> is then repeated once. A failed OPEN leaves the connector
      *> closed, which is WiseOwl COBOL's documented corrected state
      *> (docs/conformance/7/DOC-A.1-105), so the second OPEN is a fresh
      *> OPEN that meets the same lock or absence again and runs the USE
      *> procedure again; it does not witness persistence. A leg fails
      *> if the OPEN succeeds, if the status is not the derived 38 or
      *> 35, or if the USE procedure is skipped. NOT WITNESSED: the
      *> third sentence of §1985:IX.1.3.4 GR4 (the condition 'remains in
      *> effect for all subsequent input-output operations'). In indexed
      *> I-O it is reached only through status '30' on an open connector
      *> (indexed files have no '34'), and '30' cannot be raised
      *> deterministically. This case does not cover that clause.
      *> Control continuing after the USE procedure for a critical
      *> status is the implementor's choice (§1985:IX.4.8.4 GR6), and
      *> WiseOwl COBOL continues with the next statement
      *> (docs/conformance/3.5, kb/Work PB5591). Statuses 35 and 38:
      *> §1985:IX.1.3.4 GRL2.4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1503.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO G85F15IA
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS F1-KEY
               FILE STATUS IS WS-STAT1.
           SELECT F2 ASSIGN TO G85F15IN
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS F2-KEY
               FILE STATUS IS WS-STAT2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC.
           05 F1-KEY  PIC X(4).
           05 F1-DATA PIC X(6).
       FD  F2
           LABEL RECORDS ARE STANDARD.
       01  F2-REC.
           05 F2-KEY  PIC X(4).
           05 F2-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT1 PIC XX VALUE SPACES.
       01  WS-STAT2 PIC XX VALUE SPACES.
       01  WS-USES1 PIC 9 VALUE 0.
       01  WS-USES2 PIC 9 VALUE 0.
       01  WS-USES1-E PIC X.
       01  WS-USES2-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR1-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ERR1-PARA.
           ADD 1 TO WS-USES1.
           MOVE WS-USES1 TO WS-USES1-E
           DISPLAY "USE F1 " WS-USES1-E " STATUS " WS-STAT1.
       ERR2-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       ERR2-PARA.
           ADD 1 TO WS-USES2.
           MOVE WS-USES2 TO WS-USES2-E
           DISPLAY "USE F2 " WS-USES2-E " STATUS " WS-STAT2.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "ABCDEFGHIJ" TO F1-REC.
           WRITE F1-REC.
           DISPLAY "WRITE F1 " WS-STAT1.
           CLOSE F1 WITH LOCK.
           DISPLAY "CLOSE F1 " WS-STAT1.
           OPEN INPUT F1.
           MOVE WS-USES1 TO WS-USES1-E
           DISPLAY "OPEN F1 #1 " WS-STAT1 " USES " WS-USES1-E.
           OPEN INPUT F1.
           MOVE WS-USES1 TO WS-USES1-E
           DISPLAY "OPEN F1 #2 " WS-STAT1 " USES " WS-USES1-E.
           OPEN INPUT F2.
           MOVE WS-USES2 TO WS-USES2-E
           DISPLAY "OPEN F2 #1 " WS-STAT2 " USES " WS-USES2-E.
           OPEN INPUT F2.
           MOVE WS-USES2 TO WS-USES2-E
           DISPLAY "OPEN F2 #2 " WS-STAT2 " USES " WS-USES2-E.
           EXIT PROGRAM.
       END PROGRAM G85F1503.
      *>--- test
      *> id: 1985-GR-IX_1_3_4-5
      *> rules: [1985-GR-IX.1.3.4-5]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.4 GR5 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGERR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-DATA  PIC X(16).
       WORKING-STORAGE SECTION.
       01  FS.
           05 FS-1     PIC X.
           05 FS-2     PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       IX-ERR-PARA.
           DISPLAY "STATUS KEY 1 = " FS-1.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           DISPLAY "FIRST OPEN " FS-1.
           OPEN OUTPUT IX-FILE.
           DISPLAY "NO LOGIC ERROR".
           EXIT PROGRAM.
       END PROGRAM LOGERR.
      *>--- test
      *> id: g85_f16_03
      *> rules: [1985-GR-IX.1.3.4-5, 1985-GR-IX.1.3.5-L2.1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.1.3.4 GR5 - the logic error class of an indexed
      *> file. File SQF (sequential access) makes the improper
      *> sequences §1985:IX.1.3.4 GRL2.5 gives one value each: 41
      *> OPEN of an open file, 47 READ and START of a file open
      *> OUTPUT, 42 CLOSE of a closed file, 43 REWRITE and DELETE in
      *> I-O mode with no successful READ before them, 46 READ after
      *> the at end condition, 49 DELETE of a file open INPUT after a
      *> successful READ, 48 WRITE of a file open INPUT. The second
      *> cause GR5 names, violating a limit defined by the user, is
      *> leg L44 on file XV: a WRITE of 3 characters where RECORD IS
      *> VARYING allows 4 to 10 is unsuccessful (§1985:VII.3.8.4
      *> GR10, §1985:IX.4.9.4 GR8) with 44 (§1985:IX.1.3.4 GRL2.5 d,
      *> item 1, level-2 text). Lines L41..L44 pin GR5: status key 1
      *> must be 4.
      *> §1985:IX.1.3.5 GRL2.1 - file DYNF (dynamic access): each
      *> statement carries INVALID KEY and NOT INVALID KEY and raises
      *> an exception that is not an invalid key condition (48 WRITE
      *> on a file open INPUT, 49 REWRITE and DELETE on it, 47 READ
      *> and START of a closed file). The USE procedure must run
      *> (USE2 line) and control must go on to the next statement:
      *> no IK- line (the condition is not an invalid key) and no
      *> NIK- line (an exception exists, so GRL2.2's NOT INVALID KEY
      *> transfer does not apply). The first WRITE succeeds and shows
      *> the NOT INVALID KEY branch as a contrast.
      *> After a critical 4x status the implementor determines the
      *> action (§1985:IX.4.8.4 GR6); WiseOwl COBOL continues with
      *> the next executable statement (docs/conformance/3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1603.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "g85f1603s.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS SQ-KEY
               FILE STATUS IS FS.
           SELECT DYNF ASSIGN TO "g85f1603d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS DY-KEY
               FILE STATUS IS FS2.
           SELECT XV ASSIGN TO "g85f1603v.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XV-KEY
               FILE STATUS IS FS.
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
           05 DY-DATA          PIC X(6).
       FD  XV
           LABEL RECORDS ARE STANDARD
           RECORD IS VARYING IN SIZE FROM 4 TO 10 CHARACTERS
               DEPENDING ON RL.
       01  XVREC.
           05 XV-KEY           PIC X(4).
           05 XV-DATA          PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS.
           05 FS-1             PIC X.
           05 FS-2             PIC X.
       01  FS2                 PIC XX.
       01  RL                  PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SQ SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQF XV.
       D-SQ-P.
           DISPLAY "USE " FS.
       D-DY SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON DYNF.
       D-DY-P.
           DISPLAY "USE2 " FS2.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       M-41.
           OPEN OUTPUT SQF.
           MOVE "A001" TO SQ-KEY.
           MOVE "DATA1" TO SQ-DATA.
           WRITE SQREC.
           DISPLAY "W1 " FS.
           OPEN OUTPUT SQF.
           DISPLAY "L41 " FS " KEY1 " FS-1.
       M-47.
           READ SQF.
           DISPLAY "L47R " FS " KEY1 " FS-1.
           MOVE "A001" TO SQ-KEY.
           START SQF KEY IS EQUAL TO SQ-KEY.
           DISPLAY "L47S " FS " KEY1 " FS-1.
       M-42.
           CLOSE SQF.
           DISPLAY "C1 " FS.
           CLOSE SQF.
           DISPLAY "L42 " FS " KEY1 " FS-1.
       M-43.
           OPEN I-O SQF.
           DISPLAY "OPEN2 " FS.
           MOVE "A001" TO SQ-KEY.
           MOVE "NEW1" TO SQ-DATA.
           REWRITE SQREC.
           DISPLAY "L43R " FS " KEY1 " FS-1.
           DELETE SQF.
           DISPLAY "L43D " FS " KEY1 " FS-1.
       M-46.
           READ SQF.
           DISPLAY "R1 " FS " " SQREC.
           READ SQF.
           DISPLAY "R2 " FS.
           READ SQF.
           DISPLAY "L46 " FS " KEY1 " FS-1.
           CLOSE SQF.
       M-49.
           OPEN INPUT SQF.
           READ SQF.
           DISPLAY "R3 " FS " " SQREC.
           DELETE SQF.
           DISPLAY "L49 " FS " KEY1 " FS-1.
       M-48.
           MOVE "B001" TO SQ-KEY.
           WRITE SQREC.
           DISPLAY "L48 " FS " KEY1 " FS-1.
           CLOSE SQF.
       M-44.
           OPEN OUTPUT XV.
           MOVE "A001" TO XVREC.
           MOVE 3 TO RL.
           WRITE XVREC.
           DISPLAY "L44 " FS " KEY1 " FS-1.
           CLOSE XV.
       M-DY.
           OPEN OUTPUT DYNF.
           MOVE "K001" TO DY-KEY.
           MOVE "DREC1" TO DY-DATA.
           WRITE DYREC
               INVALID KEY DISPLAY "IK-W0"
               NOT INVALID KEY DISPLAY "NIK-W0"
           END-WRITE.
           CLOSE DYNF.
           OPEN INPUT DYNF.
           MOVE "K002" TO DY-KEY.
           WRITE DYREC
               INVALID KEY DISPLAY "IK-W"
               NOT INVALID KEY DISPLAY "NIK-W"
           END-WRITE.
           DISPLAY "N48 " FS2.
           MOVE "K001" TO DY-KEY.
           REWRITE DYREC
               INVALID KEY DISPLAY "IK-RW"
               NOT INVALID KEY DISPLAY "NIK-RW"
           END-REWRITE.
           DISPLAY "N49R " FS2.
           DELETE DYNF
               INVALID KEY DISPLAY "IK-D"
               NOT INVALID KEY DISPLAY "NIK-D"
           END-DELETE.
           DISPLAY "N49D " FS2.
           CLOSE DYNF.
           READ DYNF
               INVALID KEY DISPLAY "IK-RD"
               NOT INVALID KEY DISPLAY "NIK-RD"
           END-READ.
           DISPLAY "N47R " FS2.
           START DYNF KEY IS EQUAL TO DY-KEY
               INVALID KEY DISPLAY "IK-ST"
               NOT INVALID KEY DISPLAY "NIK-ST"
           END-START.
           DISPLAY "N47S " FS2.
           EXIT PROGRAM.
       END PROGRAM G85F1603.
      *>--- test
      *> id: 1985-GR-IX_1_3_4-L2_1
      *> rules: [1985-GR-IX.1.3.4-L2.1]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.4 GRL2.1 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witnesses-85m drafting pass (a
      *> first draft for a 1985 rule no pass had drafted, its
      *> expectation derived from the rule's text and its citations
      *> checked with cite.py) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXDUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "IDX85M.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IK
               ALTERNATE RECORD KEY IS IA WITH DUPLICATES
               FILE STATUS IS FS1.
           SELECT OPTIONAL IXO ASSIGN TO "IDXN85M.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS OKY
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IXR.
           05  IK PIC X(3).
           05  IA PIC X(2).
       FD  IXO.
       01  IXOR.
           05  OKY PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF.
           MOVE "001" TO IK.
           MOVE "AA" TO IA.
           WRITE IXR INVALID KEY DISPLAY "W1 INVALID".
           DISPLAY "W1 " FS1.
           MOVE "002" TO IK.
           WRITE IXR INVALID KEY DISPLAY "W2 INVALID".
           DISPLAY "W2 " FS1.
           MOVE "003" TO IK.
           MOVE "BB" TO IA.
           WRITE IXR INVALID KEY DISPLAY "W3 INVALID".
           DISPLAY "W3 " FS1.
           CLOSE IXF.
           OPEN INPUT IXF.
           MOVE "AA" TO IA.
           READ IXF KEY IS IA INVALID KEY DISPLAY "R1 INVALID".
           DISPLAY "R1 " FS1 " " IK.
           READ IXF NEXT RECORD AT END DISPLAY "R2 END".
           DISPLAY "R2 " FS1 " " IK.
           READ IXF NEXT RECORD AT END DISPLAY "R3 END".
           DISPLAY "R3 " FS1 " " IK.
           CLOSE IXF.
           OPEN I-O IXO.
           DISPLAY "O1 " FS2.
           CLOSE IXO.
           OPEN INPUT IXO.
           DISPLAY "O2 " FS2.
           CLOSE IXO.
           EXIT PROGRAM.
       END PROGRAM IDXDUP.
      *>--- test
      *> id: 1985-GR-IX_1_3_4-L2_2
      *> rules: [1985-GR-IX.1.3.4-L2.2]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.4 GRL2.2 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATENDT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IKEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05  IKEY   PIC X(4).
           05  IDATA  PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT    PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "0001" TO IKEY.
           MOVE "DATA" TO IDATA.
           WRITE IREC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IFILE.
           OPEN INPUT IFILE.
           READ IFILE
               AT END DISPLAY "EARLY END".
           DISPLAY "FIRST " WS-STAT.
           READ IFILE
               AT END DISPLAY "AT END " WS-STAT.
           CLOSE IFILE.
           EXIT PROGRAM.
       END PROGRAM ATENDT.
      *>--- test
      *> id: 1985-GR-IX_1_3_4-L2_4
      *> rules: [1985-GR-IX.1.3.4-L2.4]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.4 GRL2.4 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERM3X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LK-FILE ASSIGN TO LKFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS LK-KEY
               FILE STATUS IS LK-STAT.
           SELECT NP-FILE ASSIGN TO NPFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS NP-KEY
               FILE STATUS IS NP-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  LK-FILE
           LABEL RECORDS ARE STANDARD.
       01  LK-REC.
           05  LK-KEY   PIC X(4).
           05  LK-DATA  PIC X(10).
       FD  NP-FILE
           LABEL RECORDS ARE STANDARD.
       01  NP-REC.
           05  NP-KEY   PIC X(4).
           05  NP-DATA  PIC X(10).
       WORKING-STORAGE SECTION.
       01  LK-STAT PIC XX VALUE SPACES.
       01  NP-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       LK-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON LK-FILE.
       LK-ERR-PARA.
           DISPLAY "LOCKED " LK-STAT.
           OPEN INPUT NP-FILE.
           DISPLAY "NO ERROR ON ABSENT FILE".
           EXIT PROGRAM.
       NP-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NP-FILE.
       NP-ERR-PARA.
           DISPLAY "ABSENT " NP-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN OUTPUT LK-FILE.
           CLOSE LK-FILE WITH LOCK.
           OPEN INPUT LK-FILE.
           DISPLAY "NO ERROR ON LOCKED FILE".
           EXIT PROGRAM.
       END PROGRAM PERM3X.
      *>--- test
      *> id: pb5210_close_lock_locks_physical_file_85
      *> rules: [1985-GR-IX.1.3.4-L2.4, 1985-GR-VIII.1.3.4-L2.4, 1985-GR-VII.1.3.5-L2.3, 1985-GR-VIII.4.2.4-2, 1985-GR-IX.4.2.4-2, 1985-GR-VII.4.2.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5210 -- at COBOL-85 a CLOSE WITH LOCK locks the
      *> PHYSICAL FILE, not the file-name. §1985:II.2: "The terms file
      *> referenced by file-name and file mean the physical file
      *> regardless of the file-name used in the COBOL program".
      *> §1985:IX.4.2.4 GR2 (and §1985:VIII.4.2.4 GR2, §1985:VII.4.2.4
      *> GR3): "The file is locked and cannot be opened again during
      *> this execution of this run unit." So an OPEN of that file
      *> through a SECOND file-name, in every open mode, is unsuccessful
      *> with I-O status 38 (§1985:IX.1.3.4 item d, §1985:VIII.1.3.4
      *> item d, §1985:VII.1.3.5 item e: "an OPEN statement is attempted
      *> on a file previously closed with lock"), and a READ through it
      *> then finds the file not open, 47 (§1985:VII.1.3.5 item f).
      *> Each organization is exercised: sequential, relative, indexed.
      *> S2 has a USE procedure, which each unsuccessful OPEN through it
      *> executes (§1985:VII.4.3.4 GR26 b, "Any applicable USE AFTER
      *> EXCEPTION procedure is executed"), as does the READ that finds
      *> it not open; R2 and I2 have none, and execution continues.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5210P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "pb5210s.dat" FILE STATUS IS ST.
           SELECT S2 ASSIGN TO "pb5210s.dat" FILE STATUS IS ST.
           SELECT R1 ASSIGN TO "pb5210r.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK1
               FILE STATUS IS ST.
           SELECT R2 ASSIGN TO "pb5210r.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK2
               FILE STATUS IS ST.
           SELECT I1 ASSIGN TO "pb5210i.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS K1
               FILE STATUS IS ST.
           SELECT I2 ASSIGN TO "pb5210i.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS K2
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  S1.
       01  S1-REC PIC X(4).
       FD  S2.
       01  S2-REC PIC X(4).
       FD  R1.
       01  R1-REC PIC X(4).
       FD  R2.
       01  R2-REC PIC X(4).
       FD  I1.
       01  I1-REC.
           05 K1 PIC X(4).
       FD  I2.
       01  I2-REC.
           05 K2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST  PIC XX.
       01  RK1 PIC 9(4).
       01  RK2 PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       S2-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S2.
       S2-ERR-P.
           DISPLAY "USE S2 " ST.
       END DECLARATIVES.
       MAIN SECTION.
       P-SEQ.
           OPEN OUTPUT S1.
           MOVE "SSSS" TO S1-REC.
           WRITE S1-REC.
           CLOSE S1 WITH LOCK.
           DISPLAY "SEQ CLOSE S1 WITH LOCK " ST.
           OPEN INPUT S1.
           DISPLAY "SEQ OPEN INPUT S1 " ST.
           OPEN INPUT S2.
           DISPLAY "SEQ OPEN INPUT S2 " ST.
           MOVE SPACES TO S2-REC.
           READ S2 AT END CONTINUE END-READ.
           DISPLAY "SEQ READ S2 " ST.
           OPEN OUTPUT S2.
           DISPLAY "SEQ OPEN OUTPUT S2 " ST.
           OPEN EXTEND S2.
           DISPLAY "SEQ OPEN EXTEND S2 " ST.
           OPEN I-O S2.
           DISPLAY "SEQ OPEN I-O S2 " ST.
       P-REL.
           OPEN OUTPUT R1.
           MOVE 1 TO RK1.
           MOVE "RRRR" TO R1-REC.
           WRITE R1-REC INVALID KEY CONTINUE END-WRITE.
           CLOSE R1 WITH LOCK.
           DISPLAY "REL CLOSE R1 WITH LOCK " ST.
           OPEN I-O R1.
           DISPLAY "REL OPEN I-O R1 " ST.
           OPEN INPUT R2.
           DISPLAY "REL OPEN INPUT R2 " ST.
           MOVE 1 TO RK2.
           READ R2 INVALID KEY CONTINUE END-READ.
           DISPLAY "REL READ R2 " ST.
           OPEN OUTPUT R2.
           DISPLAY "REL OPEN OUTPUT R2 " ST.
           OPEN I-O R2.
           DISPLAY "REL OPEN I-O R2 " ST.
       P-IDX.
           OPEN OUTPUT I1.
           MOVE "IIII" TO K1.
           WRITE I1-REC INVALID KEY CONTINUE END-WRITE.
           CLOSE I1 WITH LOCK.
           DISPLAY "IDX CLOSE I1 WITH LOCK " ST.
           OPEN INPUT I1.
           DISPLAY "IDX OPEN INPUT I1 " ST.
           OPEN INPUT I2.
           DISPLAY "IDX OPEN INPUT I2 " ST.
           MOVE "IIII" TO K2.
           READ I2 INVALID KEY CONTINUE END-READ.
           DISPLAY "IDX READ I2 " ST.
           OPEN OUTPUT I2.
           DISPLAY "IDX OPEN OUTPUT I2 " ST.
           OPEN I-O I2.
           DISPLAY "IDX OPEN I-O I2 " ST.
           EXIT PROGRAM.
       END PROGRAM PB5210P.
