      *>--- conformance-case
      *> id: g85_f20_05-use-85
      *> rules: [1985-GR-VIII.4.5.4-1]
      *> accept: [85, 2002, 2014]
      *> requires: [2002-B.3-16]
      *> source-format: fixed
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
