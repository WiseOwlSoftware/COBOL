      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf24_07-use-85
      *> rules: [1985-GR-VIII.4.4.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of g85_bf24_07: its one critical status (47, the last I-O statement) is displayed by
      *> the USE procedure of RLF, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the
      *> implementor).
      *> §1985:VIII.4.4.4 GR3 - "When a file is not in an open mode, no
      *> statement may be executed which references the file ...
      *> except for a MERGE statement with the USING or GIVING phrase,
      *> an OPEN statement, or a SORT statement with the USING or
      *> GIVING phrase." The relative file RLF, dynamic access:
      *>   OPEN OUTPUT RLF on a not-open file -> 00; records 1 CCC3,
      *>   2 AAA1, 3 BBB2 are written, RLF is closed.
      *>   SORT ... DESCENDING ... USING RLF GIVING SQ with both not
      *>   open; it leaves both not open (§1985:XI.4.4.4 GR6), so
      *>   OPEN I-O RLF and OPEN INPUT SQ each give 00 (an open file
      *>   gives 41); record 2 is still AAA1; SQ holds CCC3 BBB2 AAA1.
      *> Last, the forbidden form: a START on RLF after it is closed.
      *> §1985:VIII.1.3.4 4f sets I-O status 47 for a READ or START on
      *> a file not open in the input or I-O mode, shown by the USE
      *> procedure (USE-RLF=47). A 4x status is critical, so what
      *> follows the USE procedure is the implementor's; nothing after
      *> it is displayed.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B2407U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "g85bf2407r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT SQ ASSIGN TO "g85bf2407s.dat"
               FILE STATUS IS ST-S.
           SELECT SW ASSIGN TO "g85bf2407w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  RLF.
       01  RLF-REC PIC X(4).
       FD  SQ.
       01  SQ-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK   PIC 9(4).
       01  ST-R PIC XX.
       01  ST-S PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RLF.
       R-ERR-PARA.
           DISPLAY "USE-RLF=" ST-R.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RLF.
           DISPLAY "OPEN-RLF=" ST-R.
           MOVE 1 TO RK.
           MOVE "CCC3" TO RLF-REC.
           WRITE RLF-REC INVALID KEY DISPLAY "W1-INVALID".
           MOVE 2 TO RK.
           MOVE "AAA1" TO RLF-REC.
           WRITE RLF-REC INVALID KEY DISPLAY "W2-INVALID".
           MOVE 3 TO RK.
           MOVE "BBB2" TO RLF-REC.
           WRITE RLF-REC INVALID KEY DISPLAY "W3-INVALID".
           CLOSE RLF.
           SORT SW ON DESCENDING KEY SW-KEY USING RLF GIVING SQ.
           OPEN I-O RLF.
           DISPLAY "OPEN-RLF2=" ST-R.
           MOVE 2 TO RK.
           READ RLF INVALID KEY DISPLAY "R2-INVALID".
           DISPLAY "RLF2=" RLF-REC.
           CLOSE RLF.
           OPEN INPUT SQ.
           DISPLAY "OPEN-SQ=" ST-S.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ1=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ2=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ3=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF".
           CLOSE SQ.
           MOVE 1 TO RK.
           START RLF KEY IS EQUAL TO RK.
           EXIT PROGRAM.
       END PROGRAM G85B2407U.
      *>--- test
      *> id: g85_f20_04
      *> rules: [1985-GR-VIII.4.4.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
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
      *> condition. Continuing after a 4x status with no USE procedure
      *> is the implementor's choice (§1985:VIII.1.3.4); WiseOwl
      *> continues.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2004.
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
       MAIN-PARA.
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-NOTOPEN-READ=" ST-R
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
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-OUTPUT-READ=" ST-R
           MOVE 1 TO RK
           START R KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "R-SINV" END-START
           DISPLAY "R-OUTPUT-START=" ST-R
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
           MOVE "BAD9" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           DISPLAY "R-INPUT-WRITE=" ST-R
           CLOSE R
           OPEN INPUT R
           READ R AT END DISPLAY "R-AT-END" END-READ
           REWRITE R-REC
           DISPLAY "R-INPUT-REWRITE=" ST-R
           CLOSE R
           OPEN INPUT R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DELETE R RECORD
           DISPLAY "R-INPUT-DELETE=" ST-R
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
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-EXTEND-READ=" ST-R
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
           OPEN OUTPUT D
           MOVE 2 TO DK
           MOVE "DYN2" TO D-REC
           WRITE D-REC INVALID KEY DISPLAY "D-WINV" END-WRITE
           DISPLAY "D-OUTPUT-WRITE=" ST-D
           READ D INVALID KEY DISPLAY "D-RINV" END-READ
           DISPLAY "D-OUTPUT-READ=" ST-D
           START D KEY IS EQUAL TO DK
               INVALID KEY DISPLAY "D-SINV" END-START
           DISPLAY "D-OUTPUT-START=" ST-D
           CLOSE D
           OPEN I-O D
           MOVE 5 TO DK
           MOVE "DYN5" TO D-REC
           WRITE D-REC INVALID KEY DISPLAY "D-WINV" END-WRITE
           DISPLAY "D-IO-WRITE=" ST-D
           MOVE 2 TO DK
           READ D INVALID KEY DISPLAY "D-RINV" END-READ
           DISPLAY "D-IO-READ=" ST-D " " D-REC
           MOVE 3 TO DK
           START D KEY IS NOT LESS THAN DK
               INVALID KEY DISPLAY "D-SINV" END-START
           DISPLAY "D-IO-START=" ST-D
           READ D NEXT RECORD AT END DISPLAY "D-AT-END" END-READ
           DISPLAY "D-IO-READNEXT=" ST-D " " D-REC
           CLOSE D
           OPEN INPUT D
           MOVE 7 TO DK
           MOVE "BAD7" TO D-REC
           WRITE D-REC INVALID KEY DISPLAY "D-WINV" END-WRITE
           DISPLAY "D-INPUT-WRITE=" ST-D
           MOVE 2 TO DK
           REWRITE D-REC INVALID KEY DISPLAY "D-RWINV" END-REWRITE
           DISPLAY "D-INPUT-REWRITE=" ST-D
           DELETE D RECORD INVALID KEY DISPLAY "D-DINV" END-DELETE
           DISPLAY "D-INPUT-DELETE=" ST-D
           CLOSE D
           OPEN OUTPUT N
           MOVE 1 TO NK
           MOVE "RAN1" TO N-REC
           WRITE N-REC INVALID KEY DISPLAY "N-WINV" END-WRITE
           DISPLAY "N-OUTPUT-WRITE=" ST-N
           READ N INVALID KEY DISPLAY "N-RINV" END-READ
           DISPLAY "N-OUTPUT-READ=" ST-N
           CLOSE N
           OPEN I-O N
           MOVE 3 TO NK
           MOVE "RAN3" TO N-REC
           WRITE N-REC INVALID KEY DISPLAY "N-WINV" END-WRITE
           DISPLAY "N-IO-WRITE=" ST-N
           MOVE 1 TO NK
           READ N INVALID KEY DISPLAY "N-RINV" END-READ
           DISPLAY "N-IO-READ=" ST-N " " N-REC
           CLOSE N
           OPEN INPUT N
           MOVE 3 TO NK
           READ N INVALID KEY DISPLAY "N-RINV" END-READ
           DISPLAY "N-INPUT-READ=" ST-N " " N-REC
           MOVE 4 TO NK
           WRITE N-REC INVALID KEY DISPLAY "N-WINV" END-WRITE
           DISPLAY "N-INPUT-WRITE=" ST-N
           CLOSE N
           EXIT PROGRAM.
       END PROGRAM G85F2004.
