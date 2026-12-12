      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f20_04-use-85
      *> rules: [1985-GR-VIII.4.4.4-4]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of the sequential-access leg R of g85_f20_04. §1985:VIII.4.4.4 GR4: "An OPEN statement
      *> must be successfully executed prior to the execution of any of the permissible input-output statements." Every X cell of its
      *> Table 2 exercised here succeeds with 00 (OUTPUT: WRITE; INPUT: READ, START; I-O: READ, REWRITE, DELETE, START; EXTEND:
      *> WRITE), as the read-back shows. The one critical status of the run, 47, is the READ of a file open in the extend mode (a
      *> blank cell, §1985:VIII.1.3.4 "attempted on a file not open in the input or I-O mode"), the last statement; the USE
      *> procedure of R displays it and ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the
      *> implementor).
      *> §1985:VIII.4.4.4 GR4 - "An OPEN statement must be successfully
      *> executed prior to the execution of any of the permissible
      *> input-output statements", and its Table 2 (Permissible
      *> Statements) gives, for each access mode, the open modes in
      *> which READ, WRITE, REWRITE, START and DELETE may be used.
      *> Every X cell exercised here succeeds, §1985:VIII.1.3.4 "The
      *> input-output statement is successfully executed and no further
      *> information is available" = 00; every blank cell exercised
      *> gets the status §1985:VIII.1.3.4 names for it:
      *>   "The execution of a READ or START statement is attempted on
      *>   a file not open in the input or I-O mode" = 47;
      *>   "The execution of a WRITE statement is attempted on a file
      *>   not open in the I-O, output, or extend mode" = 48;
      *>   "The execution of a DELETE or REWRITE statement is attempted
      *>   on a file not open in the I-O mode" = 49.
      *> Each REWRITE or DELETE refused in the input mode follows a
      *> successful READ (sequential access) or is keyed (dynamic
      *> access), so status 43 never also applies. The never-opened
      *> READ is the "successfully executed prior" leg (47). Lines:
      *>   R  sequential access: NOTOPEN READ 47; OUTPUT WRITE x3 00,
      *>      READ 47, START 47; INPUT READ, START, READ 00, WRITE 48,
      *>      REWRITE 49, DELETE 49; I-O READ, REWRITE, READ, DELETE,
      *>      START, READ 00; EXTEND WRITE 00, READ 47; read-back
      *>      NEW1 SEQ3 SEQ4 then at end 10 (SEQ2 deleted, SEQ1
      *>      rewritten, SEQ4 appended).
      *>   D  dynamic access: OUTPUT WRITE 00, READ 47, START 47; I-O
      *>      WRITE 00, random READ 00, START 00, READ NEXT 00; INPUT
      *>      WRITE 48, REWRITE 49, DELETE 49.
      *>   N  random access: OUTPUT WRITE 00, READ 47; I-O WRITE 00,
      *>      READ 00; INPUT READ 00, WRITE 48.
      *> An INVALID KEY imperative that ran on a 4x status would add an
      *> unexpected line: 4x is a logic error, not the invalid key
      *> condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2004U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "g85f2004.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT D ASSIGN TO "g85f2004d.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS DK
               FILE STATUS IS ST-D.
           SELECT N ASSIGN TO "g85f2004n.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS NK
               FILE STATUS IS ST-N.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 R-REC PIC X(4).
       FD D.
       01 D-REC PIC X(4).
       FD N.
       01 N-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 DK PIC 9(4).
       01 NK PIC 9(4).
       01 ST-R PIC XX.
       01 ST-D PIC XX.
       01 ST-N PIC XX.
       01 S1 PIC XX.
       01 S2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON R.
       R-ERR-PARA.
           DISPLAY "R-EXTEND-READ=" ST-R
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT R
           MOVE "SEQ1" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           MOVE ST-R TO S1
           MOVE "SEQ2" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           MOVE ST-R TO S2
           MOVE "SEQ3" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           DISPLAY "R-OUTPUT-WRITE=" S1 S2 ST-R
           CLOSE R
           OPEN INPUT R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-INPUT-READ=" ST-R " " R-REC
           MOVE 3 TO RK
           START R KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "R-SINV" END-START
           DISPLAY "R-INPUT-START=" ST-R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-INPUT-READ=" ST-R " " R-REC
           CLOSE R
           OPEN I-O R
           READ R AT END DISPLAY "R-AT-END" END-READ
           MOVE ST-R TO S1
           MOVE "NEW1" TO R-REC
           REWRITE R-REC
           DISPLAY "R-IO-READ-REWRITE=" S1 ST-R
           READ R AT END DISPLAY "R-AT-END" END-READ
           MOVE ST-R TO S1
           DELETE R RECORD
           DISPLAY "R-IO-READ-DELETE=" S1 ST-R
           MOVE 3 TO RK
           START R KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "R-SINV" END-START
           MOVE ST-R TO S1
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-IO-START-READ=" S1 ST-R " " R-REC
           CLOSE R
           OPEN EXTEND R
           MOVE "SEQ4" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           DISPLAY "R-EXTEND-WRITE=" ST-R
           CLOSE R
           OPEN INPUT R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R " " R-REC
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R " " R-REC
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R " " R-REC
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R
           CLOSE R
           OPEN EXTEND R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM G85F2004U.
      *>--- test
      *> id: 1985-GR-VIII_4_4_4-5
      *> rules: [1985-GR-VIII.4.4.4-5]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.4 GR5 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELDISK
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "ALPHA" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE AT END MOVE "Y" TO WS-FLAG.
           DISPLAY REL-REC.
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           READ REL-FILE AT END MOVE "Y" TO WS-FLAG.
           MOVE "BRAVO" TO REL-REC.
           REWRITE REL-REC.
           CLOSE REL-FILE.
           OPEN EXTEND REL-FILE.
           MOVE "DELTA" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE AT END MOVE "Y" TO WS-FLAG.
           DISPLAY REL-REC.
           READ REL-FILE AT END MOVE "Y" TO WS-FLAG.
           DISPLAY REL-REC.
           CLOSE REL-FILE.
           DISPLAY "AT END " WS-FLAG.
           EXIT PROGRAM.
       END PROGRAM RELOPEN.
      *>--- test
      *> id: 1985-GR-VIII_4_4_4-7
      *> rules: [1985-GR-VIII.4.4.4-7]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.4 GR7 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELLBL.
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
       01  REL-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "LABEL TEST" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE
               AT END DISPLAY "NO RECORD"
                      CLOSE REL-FILE
                      EXIT PROGRAM.
           DISPLAY REL-REC.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM RELLBL.
      *>--- test
      *> id: g85_bf23_03
      *> rules: [1985-SR-VIII.4.4.3-2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.3 SR2 - "The files referenced in the OPEN statement need not
      *> all have the same organization or access." (Relative I-O module)
      * A PERMISSIVE rule: the compiler must accept, and run, ONE OPEN
      * statement naming files of three organizations and three access
      * modes: FQ SEQUENTIAL/ACCESS SEQUENTIAL, FR RELATIVE/ACCESS
      * RANDOM, FX INDEXED/ACCESS DYNAMIC. It is written once with
      * OUTPUT and once with INPUT.
      * DERIVATION (each citation run through scripts/spec/cite.py):
      *  - The rule makes the mixed list legal, so the program compiles
      *    at 85 (a refusal is the failure of this leg).
      *  - §1985:VIII.4.4.4 GR17: the result "is the same as if a separate OPEN
      *    statement had been written for each file-name", so each file
      *    gets its own I-O status; OUTPUT creates each file, INPUT
      *    opens it, and every OPEN and CLOSE succeeds: 00 on every
      *    status line (§1985:VIII.1.3.4 "The input-output statement is
      *    successfully executed and no further information is
      *    available").
      *  - The record read back from each file is the one written to
      *    that file, so each file connector was associated with its
      *    own file: QREC=QQQQQQ, RREC=RRRRRR, XREC=X01XXX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2303.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FQ ASSIGN TO "g85bf2303q.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-Q.
           SELECT FR ASSIGN TO "g85bf2303r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT FX ASSIGN TO "g85bf2303x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD  FQ.
       01  Q-REC PIC X(6).
       FD  FR.
       01  R-REC PIC X(6).
       FD  FX.
       01  X-REC.
           05 X-KEY PIC X(3).
           05 X-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01  RK   PIC 9(4).
       01  ST-Q PIC XX.
       01  ST-R PIC XX.
       01  ST-X PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FQ FR FX.
           DISPLAY "OUTQ=" ST-Q.
           DISPLAY "OUTR=" ST-R.
           DISPLAY "OUTX=" ST-X.
           MOVE "QQQQQQ" TO Q-REC.
           WRITE Q-REC.
           MOVE 1 TO RK.
           MOVE "RRRRRR" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "RWINV".
           MOVE "X01" TO X-KEY.
           MOVE "XXX" TO X-VAL.
           WRITE X-REC INVALID KEY DISPLAY "XWINV".
           CLOSE FQ FR FX.
           DISPLAY "CLSQ=" ST-Q.
           DISPLAY "CLSR=" ST-R.
           DISPLAY "CLSX=" ST-X.
           MOVE SPACES TO Q-REC R-REC X-REC.
           OPEN INPUT FQ FR FX.
           DISPLAY "INQ=" ST-Q.
           DISPLAY "INR=" ST-R.
           DISPLAY "INX=" ST-X.
           READ FQ AT END DISPLAY "QEOF".
           DISPLAY "QREC=" Q-REC.
           MOVE 1 TO RK.
           READ FR INVALID KEY DISPLAY "RINV".
           DISPLAY "RREC=" R-REC.
           READ FX NEXT RECORD AT END DISPLAY "XEOF".
           DISPLAY "XREC=" X-REC.
           CLOSE FQ FR FX.
           EXIT PROGRAM.
       END PROGRAM G85BF2303.
