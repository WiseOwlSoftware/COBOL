      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf27_01
      *> rules: [1985-GR-VII.4.5.4-8]
      *> accept: [85]
      *>---
      *> §1985:VII.4.5.4 GR8 - "The execution of the REWRITE statement
      *> releases a logical record to the operating system." A
      *> sequential mass storage file is updated in place: record 2 is
      *> read and REWRITTEN, the record area is then overwritten, the
      *> file is read on, closed and read back.
      *> DERIVATION.
      *>  RW-STATUS=00: the REWRITE is successful (GR7 updates the
      *>   I-O status; VII.1.3.5 successful completion is 00).
      *>  NEXT=CCCC: §1985:VII.4.5.4 GR6, the file position indicator
      *>   is not affected, so the next READ takes record 3.
      *>  REC1..REC3: GR8 released the replaced record to the operating
      *>   system at the REWRITE, so the file holds NEWB as record 2,
      *>   not BBBB (no update) and not ZZZZ (the record area, moved
      *>   after the REWRITE, is not what was released). REWRITE
      *>   replaces (VII.4.5.1), so the file still has 3 records and
      *>   the fourth READ is at end, I-O status 10.
      *> Each leg fails if the record is never released (BBBB), is
      *> taken from the record area later (ZZZZ), or is added (no EOF).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2701.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "g85bf2701.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       P-CREATE.
           OPEN OUTPUT SQ-FILE.
           MOVE "AAAA" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "BBBB" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "CCCC" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
       P-REWRITE.
           OPEN I-O SQ-FILE.
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           MOVE "NEWB" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "RW-STATUS=" SQ-STATUS.
           MOVE "ZZZZ" TO SQ-REC.
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           DISPLAY "NEXT=" SQ-REC.
           CLOSE SQ-FILE.
       P-CHECK.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           DISPLAY "REC1=" SQ-REC.
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           DISPLAY "REC2=" SQ-REC.
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           DISPLAY "REC3=" SQ-REC.
           READ SQ-FILE AT END DISPLAY "EOF=" SQ-STATUS.
           CLOSE SQ-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF2701.
      *>--- test
      *> id: 1985-SR-VII_4_5_3-1
      *> rules: [1985-SR-VII.4.5.3-1]
      *> portable: unverified
      *>---
      *> §1985:VII.4.5.3 SR1 (THE REWRITE STATEMENT). A refusal: the
      *> rule forbids line 17 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6827 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O F1.
           READ F1 AT END STOP RUN.
           REWRITE F1-REC FROM F1-REC.
           CLOSE F1.
           STOP RUN.
      *>--- test
      *> id: pb6752-seq-write-rewrite-status-use-85
      *> rules: [1985-SR-VII.4.5.3-2, 1985-GR-III.2-p110]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR2: "must have been a successfully executed
      *> READ statement"
      *> A program contained in the program that describes the file
      *> writes and rewrites its records through the global names
      *> without describing them again, and the I-O status of the
      *> file is updated for them; a REWRITE after OPEN I-O with no
      *> READ ends 43.
      *> Sibling of the withdrawn pb6752-seq-write-rewrite-status
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752Z.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6752s.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  SST PIC XX.
       01  STAGE PIC X(8) IS GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SF.
       D1-P.
           DISPLAY "USE " SST.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "FIRST   " TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6752ZW".
           DISPLAY "W1 " SST.
           MOVE "SECOND  " TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6752ZW".
           DISPLAY "W2 " SST.
           CLOSE SF.
           OPEN I-O SF.
           READ SF AT END DISPLAY "EOF".
           MOVE "ZZ" TO SST.
           CALL "PB6752ZR".
           DISPLAY "R1 " SST.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" SREC "]".
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" SREC "]".
           CLOSE SF.
           OPEN I-O SF.
           REWRITE SREC.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752ZW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO SREC.
           WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6752ZW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752ZR.
       PROCEDURE DIVISION.
       RW-PARA.
           MOVE "CHANGED " TO SREC.
           REWRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6752ZR.
       END PROGRAM PB6752Z.
