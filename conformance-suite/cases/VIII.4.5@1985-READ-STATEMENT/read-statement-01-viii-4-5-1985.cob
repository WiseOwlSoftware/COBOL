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
