      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f20_05-use-85
      *> rules: [1985-GR-VIII.4.5.4-1]
      *> accept: [85]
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
           EXIT PROGRAM.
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
           EXIT PROGRAM.
       END PROGRAM G85F2005U.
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
           EXIT PROGRAM.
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
           EXIT PROGRAM.
       END PROGRAM R85RD11.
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
