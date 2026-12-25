      *>--- conformance-case
      *> id: g85_f20_04-use-85
      *> rules: [1985-GR-VIII.4.4.4-4, 1985-SR-VIII.4.7.3-1]
      *> accept: [85, 2002]
      *> requires: [A.3-31, A.3-32, A.3-34, A.3-35]
      *> source-format: fixed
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
           STOP RUN.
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
           STOP RUN.
