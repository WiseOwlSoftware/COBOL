      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_4_4_4-14
      *> rules: [1985-GR-IX.4.4.4-14]
      *> accept: [85]
      *>---
      *> §1985:IX.4.4.4 GR14 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LBLIO.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IDX-FILE ASSIGN TO IDXFILE
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS SEQUENTIAL
000900         RECORD KEY IS IDX-KEY
001000         FILE STATUS IS WS-STAT.
001100 DATA DIVISION.
001200 FILE SECTION.
001300 FD  IDX-FILE
001400     LABEL RECORDS ARE STANDARD.
001500 01  IDX-REC.
001600     05 IDX-KEY  PIC X(4).
001700     05 IDX-DATA PIC X(8).
001800 WORKING-STORAGE SECTION.
001900 01  WS-STAT PIC XX.
002000 PROCEDURE DIVISION.
002100 MAIN-PARA.
002200     OPEN OUTPUT IDX-FILE.
002300     MOVE "K001" TO IDX-KEY.
002400     MOVE "ORIGINAL" TO IDX-DATA.
002500     WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAILED".
002600     CLOSE IDX-FILE.
002700     OPEN I-O IDX-FILE.
002800     DISPLAY "OPEN I-O STATUS " WS-STAT.
002900     READ IDX-FILE AT END DISPLAY "NO RECORD".
003000     DISPLAY IDX-KEY " " IDX-DATA.
003100     MOVE "REWRITTN" TO IDX-DATA.
003200     REWRITE IDX-REC INVALID KEY DISPLAY "REWRITE FAILED".
003300     CLOSE IDX-FILE.
003400     DISPLAY "DONE".
003500     EXIT PROGRAM.
       END PROGRAM LBLIO.
      *>--- test
      *> id: 1985-GR-IX_4_4_4-18
      *> rules: [1985-GR-IX.4.4.4-18]
      *> accept: [85]
      *>---
      *> §1985:IX.4.4.4 GR18 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. GR18TST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IX-FILE ASSIGN TO IXDISK
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS SEQUENTIAL
000900         RECORD KEY IS IX-KEY
001000         FILE STATUS IS WS-STAT.
001100 DATA DIVISION.
001200 FILE SECTION.
001300 FD  IX-FILE
001400     LABEL RECORDS ARE STANDARD.
001500 01  IX-REC.
001600     05  IX-KEY  PIC X(4).
001700     05  IX-DATA PIC X(6).
001800 WORKING-STORAGE SECTION.
001900 01  WS-STAT PIC XX.
002000 PROCEDURE DIVISION.
002100 MAIN-PARA.
002200     OPEN OUTPUT IX-FILE.
002300     MOVE "0001" TO IX-KEY.
002400     MOVE "RECONE" TO IX-DATA.
002500     WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
002600     CLOSE IX-FILE.
002700     OPEN INPUT IX-FILE.
002800     DISPLAY "OPEN " WS-STAT.
002900     READ IX-FILE AT END DISPLAY "NO RECORD".
003000     DISPLAY IX-REC.
003100     CLOSE IX-FILE.
003200     EXIT PROGRAM.
       END PROGRAM GR18TST.
      *>--- test
      *> id: g85_bf25_03
      *> rules: [1985-GR-IX.4.4.4-18]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.4.4 GR18 - the record sizes of an indexed file are
      *> established when the file is created and are not changed by a
      *> later OPEN through a description of another size.
      *  GR18: "The minimum and maximum record sizes for a file are
      *  established at the time the file is created and must not
      *  subsequently be changed." GR15: "The successful execution of
      *  an OPEN statement with the OUTPUT phrase creates the file.
      *  After the successful creation of a file, that file contains
      *  no data records." GR8: a file attribute conflict makes the
      *  OPEN unsuccessful, and "The implementor defines which of the
      *  fixed file attributes are validated"; WiseOwl COBOL validates
      *  an indexed file's minimum and maximum record size
      *  (docs/conformance/7/DOC-A.1-129.md), so such a conflict is
      *  status 39 (§1985:IX.1.3.4). GR19: an unsuccessful OPEN
      *  leaves "the physical file is not affected".
      *  Both descriptions have the same RECORD KEY (4 characters at
      *  the start of the record), so only the record size differs.
      *  S1  OPEN OUTPUT IX-MAKE creates the file: sizes 20/20. 00.
      *  S2  OPEN I-O IX-BIG (30-character records): 39, OPEN fails.
      *  S3  The file keeps its creation sizes and records: IX-MAKE
      *      opens 00 and reads K001 and K002 00, then 10.
      *  S4  OPEN OUTPUT IX-BIG is a new creation: sizes 30/30. 00.
      *  S5  Now the 20-character description conflicts: 39.
      *  S6  IX-BIG reads its one record 00, then 10.
      *  A leg fails if a status differs, if the failed S2 OPEN
      *  altered the file, or if a re-creation kept the old sizes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2503.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-MAKE ASSIGN TO "g85bf2503.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS MK-KEY
               FILE STATUS IS MK-ST.
           SELECT IX-BIG ASSIGN TO "g85bf2503.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS BG-KEY
               FILE STATUS IS BG-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-MAKE
           RECORD CONTAINS 20 CHARACTERS.
       01  MK-REC.
           05 MK-KEY  PIC X(4).
           05 MK-DATA PIC X(16).
       FD  IX-BIG
           RECORD CONTAINS 30 CHARACTERS.
       01  BG-REC.
           05 BG-KEY  PIC X(4).
           05 BG-DATA PIC X(26).
       WORKING-STORAGE SECTION.
       01  MK-ST PIC XX.
       01  BG-ST PIC XX.
       01  N     PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IX-MAKE.
           DISPLAY "S1-CREATE=" MK-ST.
           MOVE "K001" TO MK-KEY.
           MOVE "FIRST" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W1-INVALID".
           MOVE "K002" TO MK-KEY.
           MOVE "SECOND" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W2-INVALID".
           CLOSE IX-MAKE.
           OPEN I-O IX-BIG.
           DISPLAY "S2-IO-30=" BG-ST.
           IF BG-ST = "00"
               CLOSE IX-BIG.
           OPEN INPUT IX-MAKE.
           DISPLAY "S3-OPEN-20=" MK-ST.
           PERFORM READ-MAKE 3 TIMES.
           CLOSE IX-MAKE.
           OPEN OUTPUT IX-BIG.
           DISPLAY "S4-RECREATE=" BG-ST.
           MOVE "K009" TO BG-KEY.
           MOVE "THIRTY" TO BG-DATA.
           WRITE BG-REC INVALID KEY DISPLAY "S4-W-INVALID".
           CLOSE IX-BIG.
           OPEN INPUT IX-MAKE.
           DISPLAY "S5-OPEN-20=" MK-ST.
           IF MK-ST = "00"
               CLOSE IX-MAKE.
           OPEN INPUT IX-BIG.
           DISPLAY "S6-OPEN-30=" BG-ST.
           MOVE ALL "*" TO BG-REC.
           READ IX-BIG AT END DISPLAY "S6-UNEXPECTED-END".
           DISPLAY "S6-READ=" BG-ST " [" BG-REC "]".
           READ IX-BIG AT END DISPLAY "S6-END=" BG-ST.
           CLOSE IX-BIG.
           EXIT PROGRAM.
       READ-MAKE.
           ADD 1 TO N.
           MOVE ALL "*" TO MK-REC.
           READ IX-MAKE AT END DISPLAY "S3-END=" MK-ST.
           IF MK-ST = "00"
               MOVE N TO N-E
               DISPLAY "S3-READ" N-E "=" MK-ST " [" MK-REC "]".
       END PROGRAM G85BF2503.
      *>--- test
      *> id: 1985-GR-IX_4_4_4-19
      *> rules: [1985-GR-IX.4.4.4-19]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.4.4 GR19 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXOPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-A ASSIGN TO "IXOPEN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS A-KEY
               FILE STATUS IS WS-A.
           SELECT OPTIONAL IX-B ASSIGN TO "IXOPEN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS B-KEY
               FILE STATUS IS WS-B.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-A.
       01  A-REC.
           05 A-KEY   PIC X(4).
           05 A-DATA  PIC X(6).
       FD  IX-B.
       01  B-REC.
           05 B-KEY   PIC X(4).
           05 B-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-A       PIC XX VALUE "ZZ".
       01  WS-B       PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-A.
       A-ERR-PARA.
           DISPLAY "USE PROCEDURE, STATUS " WS-A.
           OPEN INPUT IX-B.
           DISPLAY "OPTIONAL OPEN OF THE SAME FILE " WS-B.
           CLOSE IX-B.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE OPEN, STATUS " WS-A.
           OPEN INPUT IX-A.
           EXIT PROGRAM.
       END PROGRAM IXOPEN.
      *>--- test
      *> id: 1985-GR-IX_4_4_4-19-use-85
      *> rules: [1985-GR-IX.4.4.4-19]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.4.4.4 GR19: "A value is placed in the I-O status
      *> associated with file-name to indicate the condition that
      *> caused the OPEN statement to be unsuccessful." The
      *> unsuccessful OPEN INPUT of an absent file sets status 35 and
      *> then executes the USE procedure, which sees that status. A
      *> use-ends-run test (kb/Work PB6888): the one critical status is
      *> shown inside the USE procedure, which ends the run unit with
      *> STOP RUN, so what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688812.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-A ASSIGN TO "IXOPEN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS A-KEY
               FILE STATUS IS WS-A.
           SELECT OPTIONAL IX-B ASSIGN TO "IXOPEN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS B-KEY
               FILE STATUS IS WS-B.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-A.
       01  A-REC.
           05 A-KEY   PIC X(4).
           05 A-DATA  PIC X(6).
       FD  IX-B.
       01  B-REC.
           05 B-KEY   PIC X(4).
           05 B-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-A       PIC XX VALUE "ZZ".
       01  WS-B       PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-A.
       A-ERR-PARA.
           DISPLAY "USE PROCEDURE, STATUS " WS-A.
           OPEN INPUT IX-B.
           DISPLAY "OPTIONAL OPEN OF THE SAME FILE " WS-B.
           CLOSE IX-B.
           STOP RUN.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE OPEN, STATUS " WS-A.
           OPEN INPUT IX-A.
           STOP RUN.
      *>--- test
      *> id: g85_bf24_03
      *> rules: [1985-GR-IX.4.4.4-2]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.4.4.4 GR2 - "If the file connector associated with
      *> file-name is an external file connector, there is only one
      *> record area associated with the file connector for the run
      *> unit." An indexed EXTERNAL file in random access, described
      *> identically in G85BF2403 and its contained G85BF2403S. The
      *> caller OPENs it and MOVEs K001MAIN01 into its record area;
      *> the contained program sees it (SUB-SEES=K001MAIN01), WRITEs
      *> K002SUBW02 and leaves K003SUBL03 in the area; the caller sees
      *> that (MAIN-SEES=K003SUBL03) and WRITEs its area, so the prime
      *> key written is K003, never K001. Read back by key: K002 and
      *> K003 are found, K001 is not (the invalid key condition,
      *> K001-ABSENT). A program-private record area fails SUB-SEES,
      *> MAIN-SEES and finds K001 instead of K003.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2403.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "g85bf2403.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XF-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-REC.
           05 XF-KEY PIC X(4).
           05 XF-VAL PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           MOVE "K001MAIN01" TO XF-REC.
           CALL "G85BF2403S".
           DISPLAY "MAIN-SEES=" XF-REC.
           WRITE XF-REC INVALID KEY DISPLAY "W1-INVALID".
           CLOSE XF.
           OPEN INPUT XF.
           MOVE "K002" TO XF-KEY.
           READ XF INVALID KEY DISPLAY "K002-ABSENT".
           DISPLAY "R2=" XF-REC.
           MOVE "K003" TO XF-KEY.
           READ XF INVALID KEY DISPLAY "K003-ABSENT".
           DISPLAY "R3=" XF-REC.
           MOVE "K001" TO XF-KEY.
           READ XF INVALID KEY DISPLAY "K001-ABSENT".
           CLOSE XF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2403S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "g85bf2403.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XF-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-REC.
           05 XF-KEY PIC X(4).
           05 XF-VAL PIC X(6).
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB-SEES=" XF-REC.
           MOVE "K002SUBW02" TO XF-REC.
           WRITE XF-REC INVALID KEY DISPLAY "W2-INVALID".
           MOVE "K003SUBL03" TO XF-REC.
           EXIT PROGRAM.
       END PROGRAM G85BF2403S.
       END PROGRAM G85BF2403.
