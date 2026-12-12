      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_4_5_2
      *> rules: [1985-FMT-VIII.4.5.2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.5.2 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "RELRD1"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT DYN-FILE ASSIGN TO "RELRD2"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(5).
       FD  DYN-FILE.
       01  DYN-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(5).
       01  WS-EOF PIC 9 VALUE 0.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           MOVE "REC A" TO SEQ-REC.
           WRITE SEQ-REC INVALID KEY DISPLAY "WRITE A FAILED".
           MOVE "REC B" TO SEQ-REC.
           WRITE SEQ-REC INVALID KEY DISPLAY "WRITE B FAILED".
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE.
           PERFORM READ-PARA UNTIL WS-EOF = 1.
           CLOSE SEQ-FILE.
           OPEN OUTPUT DYN-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "DYN 1" TO DYN-REC.
           WRITE DYN-REC INVALID KEY DISPLAY "WRITE 1 FAILED".
           MOVE 3 TO WS-KEY.
           MOVE "DYN 3" TO DYN-REC.
           WRITE DYN-REC INVALID KEY DISPLAY "WRITE 3 FAILED".
           CLOSE DYN-FILE.
           OPEN INPUT DYN-FILE.
           MOVE 1 TO WS-KEY.
           READ DYN-FILE RECORD INTO WS-REC
               INVALID KEY DISPLAY "NO RECORD 1"
               NOT INVALID KEY DISPLAY "FOUND " WS-REC
           END-READ.
           READ DYN-FILE NEXT RECORD
               AT END DISPLAY "END 1"
               NOT AT END DISPLAY "NEXT " DYN-REC
           END-READ.
           READ DYN-FILE NEXT
               AT END DISPLAY "END 2"
               NOT AT END DISPLAY "NEXT " DYN-REC
           END-READ.
           MOVE 2 TO WS-KEY.
           READ DYN-FILE
               INVALID KEY DISPLAY "NO RECORD 2"
               NOT INVALID KEY DISPLAY "FOUND " DYN-REC
           END-READ.
           CLOSE DYN-FILE.
           EXIT PROGRAM.
       READ-PARA.
           READ SEQ-FILE RECORD INTO WS-REC
               AT END MOVE 1 TO WS-EOF
                   DISPLAY "END"
               NOT AT END DISPLAY WS-REC
           END-READ.
       END PROGRAM RELRD.
      *>--- test
      *> id: g85_f20_05
      *> rules: [1985-GR-VIII.4.5.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.5.4 GR1 - a READ of a relative file executes only
      *> on a file open in the input or I-O mode: "The file referenced
      *> by file-name-1 must be open in the input or I-O mode at the
      *> time this statement is executed." Both READ formats are
      *> exercised: the sequential READ of S (sequential access) and
      *> the keyed READ of K (random access). In the input and the I-O
      *> mode each READ succeeds, §1985:VIII.1.3.4 "The input-output
      *> statement is successfully executed and no further information
      *> is available" = 00, delivering the record written. Never
      *> opened, and open in the output mode (and, for S, the extend
      *> mode), each READ gets §1985:VIII.1.3.4 "The execution of a
      *> READ or START statement is attempted on a file not open in the
      *> input or I-O mode" = 47, and neither its AT END nor its
      *> INVALID KEY imperative runs (47 is a logic error). A compiler
      *> that refused the READ in the input or I-O mode, or let it
      *> through in another mode, fails a line. Continuing after a 4x
      *> status with no USE procedure is the implementor's choice
      *> (§1985:VIII.1.3.4); WiseOwl continues.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2005.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g85f2005s.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT K ASSIGN TO "g85f2005k.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS KK
               FILE STATUS IS ST-K.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       FD K.
       01 K-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 KK PIC 9(4).
       01 ST-S PIC XX.
       01 ST-K PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           READ S AT END DISPLAY "S-AT-END" END-READ
           DISPLAY "S-NOTOPEN-READ=" ST-S
           OPEN OUTPUT S
           MOVE "SSS1" TO S-REC
           WRITE S-REC INVALID KEY DISPLAY "S-WINV" END-WRITE
           MOVE "SSS2" TO S-REC
           WRITE S-REC INVALID KEY DISPLAY "S-WINV" END-WRITE
           READ S AT END DISPLAY "S-AT-END" END-READ
           DISPLAY "S-OUTPUT-READ=" ST-S
           CLOSE S
           OPEN INPUT S
           READ S AT END DISPLAY "S-AT-END" END-READ
           DISPLAY "S-INPUT-READ=" ST-S " " S-REC
           CLOSE S
           OPEN I-O S
           READ S AT END DISPLAY "S-AT-END" END-READ
           READ S AT END DISPLAY "S-AT-END" END-READ
           DISPLAY "S-IO-READ=" ST-S " " S-REC
           CLOSE S
           OPEN EXTEND S
           READ S AT END DISPLAY "S-AT-END" END-READ
           DISPLAY "S-EXTEND-READ=" ST-S
           CLOSE S
           MOVE 2 TO KK
           READ K INVALID KEY DISPLAY "K-RINV" END-READ
           DISPLAY "K-NOTOPEN-READ=" ST-K
           OPEN OUTPUT K
           MOVE "KKK2" TO K-REC
           WRITE K-REC INVALID KEY DISPLAY "K-WINV" END-WRITE
           READ K INVALID KEY DISPLAY "K-RINV" END-READ
           DISPLAY "K-OUTPUT-READ=" ST-K
           CLOSE K
           OPEN INPUT K
           MOVE SPACES TO K-REC
           READ K INVALID KEY DISPLAY "K-RINV" END-READ
           DISPLAY "K-INPUT-READ=" ST-K " " K-REC
           CLOSE K
           OPEN I-O K
           MOVE SPACES TO K-REC
           READ K INVALID KEY DISPLAY "K-RINV" END-READ
           DISPLAY "K-IO-READ=" ST-K " " K-REC
           CLOSE K
           EXIT PROGRAM.
       END PROGRAM G85F2005.
      *>--- test
      *> id: g85_f20_05-use-85
      *> rules: [1985-GR-VIII.4.5.4-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of g85_f20_05. §1985:VIII.4.5.4 GR1: "The file referenced by file-name-1 must be open in
      *> the input or I-O mode at the time this statement is executed." The READs of S (sequential) and K (keyed) in the input and I-O
      *> modes succeed with 00 and deliver the records written; the one critical status of the run, 47, is the READ of S open in the
      *> output mode (§1985:VIII.1.3.4 "attempted on a file not open in the input or I-O mode"), the last statement; the USE procedure
      *> of S displays it and ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
      *> §1985:VIII.4.5.4 GR1 - a READ of a relative file executes only
      *> on a file open in the input or I-O mode: "The file referenced
      *> by file-name-1 must be open in the input or I-O mode at the
      *> time this statement is executed." Both READ formats are
      *> exercised: the sequential READ of S (sequential access) and
      *> the keyed READ of K (random access). In the input and the I-O
      *> mode each READ succeeds, §1985:VIII.1.3.4 "The input-output
      *> statement is successfully executed and no further information
      *> is available" = 00, delivering the record written. Never
      *> opened, and open in the output mode (and, for S, the extend
      *> mode), each READ gets §1985:VIII.1.3.4 "The execution of a
      *> READ or START statement is attempted on a file not open in the
      *> input or I-O mode" = 47, and neither its AT END nor its
      *> INVALID KEY imperative runs (47 is a logic error). A compiler
      *> that refused the READ in the input or I-O mode, or let it
      *> through in another mode, fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2005U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g85f2005s.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT K ASSIGN TO "g85f2005k.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS KK
               FILE STATUS IS ST-K.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       FD K.
       01 K-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 KK PIC 9(4).
       01 ST-S PIC XX.
       01 ST-K PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S.
       S-ERR-PARA.
           DISPLAY "S-OUTPUT-READ=" ST-S
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT S
           MOVE "SSS1" TO S-REC
           WRITE S-REC INVALID KEY DISPLAY "S-WINV" END-WRITE
           MOVE "SSS2" TO S-REC
           WRITE S-REC INVALID KEY DISPLAY "S-WINV" END-WRITE
           CLOSE S
           OPEN INPUT S
           READ S AT END DISPLAY "S-AT-END" END-READ
           DISPLAY "S-INPUT-READ=" ST-S " " S-REC
           CLOSE S
           OPEN I-O S
           READ S AT END DISPLAY "S-AT-END" END-READ
           READ S AT END DISPLAY "S-AT-END" END-READ
           DISPLAY "S-IO-READ=" ST-S " " S-REC
           CLOSE S
           OPEN OUTPUT K
           MOVE 2 TO KK
           MOVE "KKK2" TO K-REC
           WRITE K-REC INVALID KEY DISPLAY "K-WINV" END-WRITE
           CLOSE K
           OPEN INPUT K
           MOVE SPACES TO K-REC
           READ K INVALID KEY DISPLAY "K-RINV" END-READ
           DISPLAY "K-INPUT-READ=" ST-K " " K-REC
           CLOSE K
           OPEN I-O K
           MOVE SPACES TO K-REC
           READ K INVALID KEY DISPLAY "K-RINV" END-READ
           DISPLAY "K-IO-READ=" ST-K " " K-REC
           CLOSE K
           OPEN OUTPUT S
           READ S AT END DISPLAY "S-AT-END" END-READ
           DISPLAY "NOT REACHED"
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_4_5_4-10
      *> rules: [1985-GR-VIII.4.5.4-10]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.5.4 GR10 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELEOF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "ATEND1"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S1.
           SELECT OPTIONAL F2 ASSIGN TO "ATEND2"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S2.
           SELECT F3W ASSIGN TO "ATEND3"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
                   RELATIVE KEY IS K3W
               FILE STATUS IS S3W.
           SELECT F3R ASSIGN TO "ATEND3"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
                   RELATIVE KEY IS K3R
               FILE STATUS IS S3R.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       FD  F2
           LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(10).
       FD  F3W
           LABEL RECORDS ARE STANDARD.
       01  R3W.
           05  R3W-TEXT PIC X(7).
           05  R3W-NO   PIC 99.
       FD  F3R
           LABEL RECORDS ARE STANDARD.
       01  R3R PIC X(9).
       WORKING-STORAGE SECTION.
       01  S1  PIC XX VALUE "99".
       01  S2  PIC XX VALUE "99".
       01  S3W PIC XX VALUE "99".
       01  S3R PIC XX VALUE "99".
       01  K3W PIC 99 VALUE ZERO.
       01  K3R PIC 9 VALUE ZERO.
       01  CNT PIC 99 VALUE ZERO.
       01  LAST-REC PIC X(9) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       USE1-P.
           DISPLAY "USE PROCEDURE " S1.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "RECORD-ONE" TO R1.
           WRITE R1
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE F1.
           OPEN INPUT F1.
           READ F1
               AT END DISPLAY "UNEXPECTED END"
               NOT AT END DISPLAY "READ 1 " R1
           END-READ.
           READ F1
               AT END DISPLAY "AT END " S1
               NOT AT END DISPLAY "UNEXPECTED RECORD"
           END-READ.
           DISPLAY "AFTER READ 2".
           CLOSE F1.
           OPEN INPUT F1.
           READ F1
               AT END DISPLAY "UNEXPECTED END".
           READ F1.
           DISPLAY "AFTER READ 4".
           CLOSE F1.
           OPEN INPUT F2.
           READ F2
               AT END DISPLAY "OPTIONAL AT END " S2.
           CLOSE F2.
           OPEN OUTPUT F3W.
           PERFORM WRITE-3 10 TIMES.
           CLOSE F3W.
           OPEN INPUT F3R.
           PERFORM READ-3 10 TIMES.
           CLOSE F3R.
           DISPLAY "LAST RECORD " LAST-REC.
           EXIT PROGRAM.
       WRITE-3.
           ADD 1 TO CNT.
           MOVE "RECORD " TO R3W-TEXT.
           MOVE CNT TO R3W-NO.
           WRITE R3W
               INVALID KEY DISPLAY "WRITE FAILED".
       READ-3.
           READ F3R
               AT END DISPLAY "KEY TOO SMALL " S3R
               NOT AT END MOVE R3R TO LAST-REC.
       END PROGRAM RELEOF.
      *>--- test
      *> id: 1985-GR-VIII_4_5_4-11
      *> rules: [1985-GR-VIII.4.5.4-11]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.4.5.4 GR11 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RD11.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-F ASSIGN TO "r85rd11.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-F.
       01  RL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK PIC 9(4).
       01  WS-INTO PIC X(6).
       PROCEDURE DIVISION.
       DECLARATIVES.
       RL-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-F.
       RL-ERR-1.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-1.
           OPEN OUTPUT REL-F.
           MOVE 1 TO RK.
           MOVE "AAAA" TO RL-REC.
           WRITE RL-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE 2 TO RK.
           MOVE "BBBB" TO RL-REC.
           WRITE RL-REC INVALID KEY DISPLAY "W2 INVALID".
           MOVE 4 TO RK.
           MOVE "DDDD" TO RL-REC.
           WRITE RL-REC INVALID KEY DISPLAY "W4 INVALID".
           CLOSE REL-F.
           OPEN INPUT REL-F.
           MOVE "XX" TO FS.
           MOVE SPACES TO WS-INTO.
           READ REL-F NEXT RECORD INTO WS-INTO
               AT END DISPLAY "R1 AT END"
               NOT AT END DISPLAY "R1 NOT AT END"
           END-READ.
           DISPLAY "R1 " FS " " RL-REC " " WS-INTO ".".
           MOVE "XX" TO FS.
           READ REL-F NEXT RECORD
               AT END DISPLAY "R2 AT END"
           END-READ.
           DISPLAY "R2 " FS " " RL-REC.
           MOVE 1 TO RK.
           MOVE "XX" TO FS.
           MOVE SPACES TO WS-INTO.
           READ REL-F RECORD INTO WS-INTO
               INVALID KEY DISPLAY "R3 INVALID KEY"
               NOT INVALID KEY DISPLAY "R3 NOT INVALID KEY"
           END-READ.
           DISPLAY "R3 " FS " " RL-REC " " WS-INTO ".".
           MOVE "XX" TO FS.
           READ REL-F NEXT RECORD
               AT END DISPLAY "R4 AT END"
           END-READ.
           DISPLAY "R4 " FS " " RL-REC.
           CLOSE REL-F.
           MOVE "XX" TO FS.
           READ REL-F NEXT RECORD
               AT END DISPLAY "R5 AT END"
               NOT AT END DISPLAY "R5 NOT AT END"
           END-READ.
           DISPLAY "R5 RETURNED " FS.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_4_5_4-12
      *> rules: [1985-GR-VIII.4.5.4-12]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.5.4 GR12 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RD12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-M ASSIGN TO "r85rd12m.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-M.
       01  RM-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RM-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-M.
       RM-ERR-1.
           DISPLAY "M-USE " FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-1.
           CALL "R85RD12S".
           DISPLAY "M0 BACK FROM CALL".
           OPEN OUTPUT REL-M.
           MOVE "AAAA" TO RM-REC.
           WRITE RM-REC.
           MOVE "BBBB" TO RM-REC.
           WRITE RM-REC.
           CLOSE REL-M.
           OPEN INPUT REL-M.
           READ REL-M RECORD AT END DISPLAY "M1 AT END".
           DISPLAY "M1 " FS " " RM-REC.
           READ REL-M RECORD AT END DISPLAY "M2 AT END".
           DISPLAY "M2 " FS " " RM-REC.
           READ REL-M RECORD AT END DISPLAY "M3 AT END " FS.
           MOVE "XX" TO FS.
           READ REL-M RECORD
               AT END DISPLAY "M4 AT END " FS
               NOT AT END DISPLAY "M4 NOT AT END " FS
           END-READ.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RD12S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-S ASSIGN TO "r85rd12s.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-S.
       01  RS-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       RS-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-S.
       RS-ERR-1.
           DISPLAY "S-USE " FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       SUB-SEC SECTION.
       SUB-1.
           OPEN OUTPUT REL-S.
           MOVE 1 TO RK.
           MOVE "AAAA" TO RS-REC.
           WRITE RS-REC INVALID KEY DISPLAY "SW1 INVALID".
           MOVE 2 TO RK.
           MOVE "BBBB" TO RS-REC.
           WRITE RS-REC INVALID KEY DISPLAY "SW2 INVALID".
           CLOSE REL-S.
           OPEN INPUT REL-S.
           READ REL-S NEXT RECORD AT END DISPLAY "S1 AT END".
           DISPLAY "S1 " FS " " RS-REC.
           MOVE 9 TO RK.
           READ REL-S RECORD
               INVALID KEY DISPLAY "S2 INVALID KEY " FS
               NOT INVALID KEY DISPLAY "S2 NOT INVALID KEY"
           END-READ.
           MOVE "XX" TO FS.
           READ REL-S NEXT RECORD
               AT END DISPLAY "S3 AT END " FS
               NOT AT END DISPLAY "S3 NOT AT END " RS-REC
           END-READ.
       SUB-EXIT.
           EXIT PROGRAM.
       END PROGRAM R85RD12S.
       END PROGRAM R85RD12.
      *>--- test
      *> id: 1985-GR-VIII_4_5_4-12-use-85
      *> rules: [1985-GR-VIII.4.5.4-12]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of 1985-GR-VIII_4_5_4-12, its main program alone. §1985:VIII.4.5.4 GR12: "Following the
      *> unsuccessful execution of a READ statement, the content of the associated record area is undefined and the file position
      *> indicator is set to indicate that no valid next record has been established." The READ that finds the file at its end (10, its
      *> AT END phrase runs) is unsuccessful, so the READ after it finds no valid next record (GR4a, §1985:VIII.4.5.4 GR4: "no valid
      *> next record has been established, execution of the READ statement is unsuccessful"), status 46, the one critical status of
      *> the run, shown by the USE procedure, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to
      *> the implementor).
      *> §1985:VIII.4.5.4 GR12 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RD12U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-M ASSIGN TO "r85rd12m.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-M.
       01  RM-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RM-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-M.
       RM-ERR-1.
           DISPLAY "M-USE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-1.
           OPEN OUTPUT REL-M.
           MOVE "AAAA" TO RM-REC.
           WRITE RM-REC.
           MOVE "BBBB" TO RM-REC.
           WRITE RM-REC.
           CLOSE REL-M.
           OPEN INPUT REL-M.
           READ REL-M RECORD AT END DISPLAY "M1 AT END".
           DISPLAY "M1 " FS " " RM-REC.
           READ REL-M RECORD AT END DISPLAY "M2 AT END".
           DISPLAY "M2 " FS " " RM-REC.
           READ REL-M RECORD AT END DISPLAY "M3 AT END " FS.
           MOVE "XX" TO FS.
           READ REL-M RECORD
               AT END DISPLAY "M4 AT END " FS
               NOT AT END DISPLAY "M4 NOT AT END " FS
           END-READ.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: g85_bf29_02-use-85
      *> rules: [1985-GR-VIII.4.5.4-13, 1985-GR-VIII.4.5.4-4]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of the RX legs of g85_bf29_02, with DK wide enough (PIC 99) for every record number, so
      *> the branch of GR10 that depends on the key item's size (N4 of the original) is not used. The READ NEXT of a dynamic file
      *> retrieves the next logical record (§1985:VIII.4.5.4 GR13); the file position indicator set by OPEN and START selects the
      *> first record whose number is not less than it, one set by a READ the first greater (GR4 c, d); the READ that finds no
      *> next record is at end 10; the READ after it finds no valid next record (GR4a, GR12): 46, the one critical status of the
      *> run, shown by the USE procedure of RX, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows
      *> it to the implementor).
      *
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B2902U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RW ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WK
               FILE STATUS IS FS-W.
           SELECT RX ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS DK
               FILE STATUS IS FS-D.
           SELECT RE ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS EK
               FILE STATUS IS FS-E.
           SELECT OPTIONAL RO ASSIGN TO "g85bf2902n.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS OK
               FILE STATUS IS FS-O.
       DATA DIVISION.
       FILE SECTION.
       FD  RW.
       01  WREC PIC X(5).
       FD  RX.
       01  DREC PIC X(5).
       FD  RE.
       01  EREC PIC X(5).
       FD  RO.
       01  OREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WK   PIC 99.
       01  DK   PIC 99.
       01  EK   PIC 99.
       01  OK   PIC 99.
       01  FS-W PIC XX.
       01  FS-D PIC XX.
       01  FS-E PIC XX.
       01  FS-O PIC XX.
       01  DK-E PIC Z9.
       01  EK-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RX-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RX.
       RX-ERR-PARA.
           DISPLAY "USE RX " FS-D.
           STOP RUN.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN OUTPUT RW.
           MOVE 2 TO WK.
           MOVE "REC02" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W2 INVALID " FS-W.
           MOVE 5 TO WK.
           MOVE "REC05" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W5 INVALID " FS-W.
           MOVE 7 TO WK.
           MOVE "REC07" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W7 INVALID " FS-W.
           MOVE 12 TO WK.
           MOVE "REC12" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W12 INVALID " FS-W.
           CLOSE RW.
           OPEN INPUT RX.
           MOVE 2 TO DK.
           READ RX INVALID KEY
           DISPLAY "R1 INVALID " FS-D
               NOT INVALID KEY
               DISPLAY "R1 " DREC " " FS-D.
           READ RX NEXT AT END
           DISPLAY "N6 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N6 " DREC " " FS-D " " DK-E.
           CLOSE RX.
           OPEN INPUT RX.
           READ RX NEXT AT END
           DISPLAY "N1 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N1 " DREC " " FS-D " " DK-E.
           MOVE 5 TO DK.
           START RX KEY IS EQUAL TO DK
               INVALID KEY
               DISPLAY "ST INVALID " FS-D.
           READ RX NEXT AT END
           DISPLAY "N2 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N2 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N3 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N3 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N4 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N4 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N5 AT END " FS-D.
           READ RX NEXT AT END
           DISPLAY "N7 AT END " FS-D.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: g85_bf30_02
      *> rules: [1985-GR-VIII.4.5.4-14]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.5.4 GR14 - for a relative file with the RELATIVE
      *> KEY phrase, a format 1 READ "moves the relative record number
      *> of the record made available to the relative key data item
      *> according to the rules for the MOVE statement".
      *> The file holds records 2, 5 and 7 only (written by key,
      *> §1985:VIII.4.9.4 GR11b), so the stored numbers are not a
      *> count of reads.  The key item is clobbered (9999 / 99) before
      *> EVERY read, so each printed key can only come from the store
      *> GR14 requires; a missing store prints 9999 or 99.
      *> Leg D: dynamic access, READ NEXT (§1985:VIII.4.5.4 GR4c and
      *> GR4d select 2, then 5, then 7): KD must read 0002, 0005, 0007.
      *> Leg S: sequential access with RELATIVE KEY (the ACCESS MODE
      *> format's SEQUENTIAL [RELATIVE KEY IS data-name-1]) over the
      *> same physical file: KS is PIC 9(2), so the MOVE rules give
      *> 02, 05, 07 (a store of the raw 4-digit number would not fit).
      *> The fourth read of each leg is the at end condition: status 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT D ASSIGN TO "g85bf3002.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS KD
               FILE STATUS IS DS.
           SELECT S ASSIGN TO "g85bf3002.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS KS
               FILE STATUS IS SS.
       DATA DIVISION.
       FILE SECTION.
       FD D.
       01 D-REC PIC X(4).
       FD S.
       01 S-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 DS PIC XX.
       01 SS PIC XX.
       01 KD PIC 9(4).
       01 KS PIC 9(2).
       01  KD-E PIC ZZZ9.
       01  KS-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT D.
           MOVE 5 TO KD.
           MOVE "R005" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "W5-IK".
           MOVE 2 TO KD.
           MOVE "R002" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "W2-IK".
           MOVE 7 TO KD.
           MOVE "R007" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "W7-IK".
           CLOSE D.
           OPEN INPUT D.
           MOVE 9999 TO KD.
           READ D NEXT AT END DISPLAY "D1-ATEND".
           MOVE KD TO KD-E
           DISPLAY "D1=" DS " " KD-E " " D-REC.
           MOVE 9999 TO KD.
           READ D NEXT AT END DISPLAY "D2-ATEND".
           MOVE KD TO KD-E
           DISPLAY "D2=" DS " " KD-E " " D-REC.
           MOVE 9999 TO KD.
           READ D NEXT AT END DISPLAY "D3-ATEND".
           MOVE KD TO KD-E
           DISPLAY "D3=" DS " " KD-E " " D-REC.
           READ D NEXT AT END DISPLAY "D4-ATEND=" DS.
           CLOSE D.
           OPEN INPUT S.
           MOVE 99 TO KS.
           READ S AT END DISPLAY "S1-ATEND".
           MOVE KS TO KS-E
           DISPLAY "S1=" SS " " KS-E " " S-REC.
           MOVE 99 TO KS.
           READ S AT END DISPLAY "S2-ATEND".
           MOVE KS TO KS-E
           DISPLAY "S2=" SS " " KS-E " " S-REC.
           MOVE 99 TO KS.
           READ S AT END DISPLAY "S3-ATEND".
           MOVE KS TO KS-E
           DISPLAY "S3=" SS " " KS-E " " S-REC.
           READ S AT END DISPLAY "S4-ATEND=" SS.
           CLOSE S.
           EXIT PROGRAM.
       END PROGRAM G85BF3002.
      *>--- test
      *> id: w85_pb370_read_relative_invalid_key
      *> rules: [1985-GR-VIII.4.5.4-15]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb370_read_relative_invalid_key, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VIII.4.5.4 GR15 "For a relative file, execution
      *>     of a format 2 READ statement sets the file"
      *> ISO §2023:14.9.30.4 GR29: "For a relative file, execution of a READ
      *> statement sets the file position indicator to the value
      *> contained in the data item referenced by the RELATIVE KEY
      *> clause for the file, and the record whose relative record
      *> number equals the file position indicator is made available in
      *> the record area associated with file-name-1. If the physical
      *> file does not contain such a record, the invalid key condition
      *> exists and execution of the READ statement is unsuccessful.
      *> (See 9.1.14, Invalid key condition.)"
      *> §2023:9.1.14 (item 2): with INVALID KEY written, control goes to its
      *> imperative statement and no exception procedure runs; 3): with
      *> no INVALID KEY phrase, "any applicable exception processing
      *> statements are executed" - here the file's USE procedure.
      *> '23' is the §2023:9.1.13.5 GR3a value: "an attempt is made to
      *> randomly access a record that does not exist in the physical
      *> file". FR holds relative record numbers 2, 4 and 5.
      *>   R4   random READ of RRN 4: found, NOT INVALID KEY, REC-4.
      *>   N4   READ NEXT: the indicator was SET FROM RK (4), so the
      *>        next record is 5.
      *>   R2   random READ of RRN 2, then N2 READ NEXT -> 4. N4 had
      *>        left the file at its last record, so only an indicator
      *>        re-set from RK (2) by the random READ can deliver 4
      *>        here.
      *>   R3   RRN 3 was never written: INVALID KEY, '23'.
      *>   R9   RRN 9 is past the last record: INVALID KEY, '23'.
      *>   R0   RRN 0 numbers no record (relative records number from
      *>        1): INVALID KEY, '23'.
      *>   R7   RRN 7, no INVALID KEY phrase: 9.1.14 3) runs the USE
      *>        procedure for FR (USE-FR 23), then the next statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370RI85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "pb370ri.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 R-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 ST PIC XX.
       01  RK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FR.
       D-FR-P.
           DISPLAY "USE-FR " ST.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT FR
           MOVE 2 TO RK MOVE "REC-2" TO R-REC WRITE R-REC
           MOVE 4 TO RK MOVE "REC-4" TO R-REC WRITE R-REC
           MOVE 5 TO RK MOVE "REC-5" TO R-REC WRITE R-REC
           CLOSE FR
           OPEN INPUT FR
           MOVE 4 TO RK
           READ FR
               INVALID KEY DISPLAY "R4 INVALID"
               NOT INVALID KEY DISPLAY "R4 FOUND"
           END-READ
           DISPLAY "R4 " ST " " R-REC
           READ FR NEXT AT END DISPLAY "N4 AT END" END-READ
           MOVE RK TO RK-E
           DISPLAY "N4 " ST " " RK-E " " R-REC
           MOVE 2 TO RK
           READ FR
               INVALID KEY DISPLAY "R2 INVALID"
           END-READ
           DISPLAY "R2 " ST " " R-REC
           READ FR NEXT AT END DISPLAY "N2 AT END" END-READ
           MOVE RK TO RK-E
           DISPLAY "N2 " ST " " RK-E " " R-REC
           MOVE 3 TO RK
           READ FR
               INVALID KEY DISPLAY "R3 INVALID"
               NOT INVALID KEY DISPLAY "R3 FOUND"
           END-READ
           DISPLAY "R3 " ST
           MOVE 9 TO RK
           READ FR
               INVALID KEY DISPLAY "R9 INVALID"
               NOT INVALID KEY DISPLAY "R9 FOUND"
           END-READ
           DISPLAY "R9 " ST
           MOVE 0 TO RK
           READ FR
               INVALID KEY DISPLAY "R0 INVALID"
               NOT INVALID KEY DISPLAY "R0 FOUND"
           END-READ
           DISPLAY "R0 " ST
           MOVE 7 TO RK
           READ FR
           DISPLAY "R7 " ST
           CLOSE FR
           EXIT PROGRAM.
       END PROGRAM PB370RI85.
      *>--- test
      *> id: 1985-GR-VIII_4_5_4-16
      *> rules: [1985-GR-VIII.4.5.4-16]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The run unit's status reading
      *> (wiseowl/status-reads/85.json) is `continues`: the program
      *> goes on past a critical I-O status (39 on reldata.txt), and
      *> its expected lines hold only where the run unit does. "Certain
      *> classes of I-O status values indicate critical error
      *> conditions" and "the implementor determines what action is
      *> taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" (§1985:VII.1.3.5; §1985:C.2 item 43), so
      *> no portable program observes those lines. The test stays out
      *> of the portable suite and WiseOwl alone runs it.
      *> Each WRITE carries INVALID KEY: the file has no USE AFTER
      *> STANDARD EXCEPTION procedure, so §1985:VIII.4.9.3 SR3
      *> requires the phrase (kb/Work PB5076).
      *> §1985:VIII.4.5.4 GR16 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLCONF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LONG-FILE ASSIGN TO "RELDATA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT-W.
           SELECT SHORT-FILE ASSIGN TO "RELDATA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT-R.
       DATA DIVISION.
       FILE SECTION.
       FD  LONG-FILE.
       01  LONG-REC         PIC X(20).
       FD  SHORT-FILE.
       01  SHORT-REC        PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT-W        PIC XX.
       01  WS-STAT-R        PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LONG-FILE.
           MOVE "ABCDEFGHIJKLMNOPQRST" TO LONG-REC.
           WRITE LONG-REC
               INVALID KEY DISPLAY "INVALID KEY".
           CLOSE LONG-FILE.
           DISPLAY "WRITTEN " WS-STAT-W.
           OPEN INPUT SHORT-FILE.
           DISPLAY "OPEN " WS-STAT-R.
           EXIT PROGRAM.
       END PROGRAM RLCONF.
      *>--- test
      *> id: 1985-GR-VIII_4_5_4-17
      *> rules: [1985-GR-VIII.4.5.4-17]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.5.4 GR17 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "A" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE AT END DISPLAY "EOF 1" END-READ
           DISPLAY "AFTER 1 " REL-REC.
           READ REL-FILE AT END DISPLAY "EOF 2" END-READ
           DISPLAY "AFTER 2".
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM RDEND.
