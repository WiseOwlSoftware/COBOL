      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf26_07-use-85
      *> rules: [1985-GR-IX.4.6.4-8]
      *> accept: [85]
      *>---
      *> §1985:IX.4.6.4 GR8: "The execution of the REWRITE statement
      *> causes the value of the I-O status of the file-name associated
      *> with record-name-1 to be updated." §1985:IX.1.3.4 p3: "any
      *> that begin with the digit 3 or 4" A REWRITE sets the I-O
      *> status (00), the record read back is the one rewritten, and a
      *> REWRITE on a file open for input ends with status 49
      *> (§1985:IX.1.3.4 GRL2.5h). A use-ends-run test (kb/Work
      *> PB6888): the one critical status is shown inside the USE
      *> procedure, which ends the run unit with STOP RUN, so what the
      *> implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688822.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "bf2607.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05  IX-KEY  PIC X(4).
           05  IX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-FILE.
       IX-ERR-1.
           DISPLAY "USE " WS-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "DATA01" TO IX-DATA.
           WRITE IX-REC.
           MOVE "K002" TO IX-KEY.
           MOVE "DATA02" TO IX-DATA.
           WRITE IX-REC.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "NEW-01" TO IX-DATA.
           MOVE "99" TO WS-STAT.
           REWRITE IX-REC INVALID KEY DISPLAY "RW1 INV " WS-STAT.
           DISPLAY "RW1 " WS-STAT.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           READ IX-FILE INVALID KEY DISPLAY "RD1 INV " WS-STAT.
           DISPLAY "RD1 " IX-DATA.
           MOVE "99" TO WS-STAT.
           REWRITE IX-REC INVALID KEY DISPLAY "RW3 INV " WS-STAT.
           EXIT PROGRAM.
       END PROGRAM PB688822.
      *>--- test
      *> id: g85_bf27_03
      *> rules: [1985-GR-IX.4.6.4-9]
      *> accept: [85]
      *>---
      *> §1985:IX.4.6.4 GR9 - "The execution of the REWRITE statement
      *> releases a logical record to the operating system." An indexed
      *> file in random access mode: the record with key K002 is read
      *> and REWRITTEN, the record area is overwritten, and K002 is read
      *> again while the file is STILL OPEN, then once more after a
      *> CLOSE.
      *> DERIVATION.
      *>  RW-STATUS=00: a successful REWRITE (GR8 updates the I-O
      *>   status; IX.1.3.4 successful completion is 00).
      *>  SAME-OPEN=K002NEWB: §1985:IX.4.5.4 GR17, a format 2 READ
      *>   makes available the record whose prime key equals the key of
      *>   reference; GR9 released K002NEWB at the REWRITE (IX.4.6.4
      *>   GR14: the record replaced is the one with that prime key),
      *>   so the file holds it - not K002BBBB (no release) and not
      *>   K002ZZZZ (the record area moved after the REWRITE).
      *>  REC1/REC3: the neighbours are untouched.
      *>  REOPEN=K002NEWB: the released record persists in the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2703.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "g85bf2703.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY
               FILE STATUS IS IX-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05  IX-KEY PIC X(4).
           05  IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01  IX-STATUS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       P-CREATE.
           OPEN OUTPUT IX-FILE.
           MOVE "K001AAAA" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE 1".
           MOVE "K002BBBB" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE 2".
           MOVE "K003CCCC" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE 3".
           CLOSE IX-FILE.
       P-REWRITE.
           OPEN I-O IX-FILE.
           MOVE "K002" TO IX-KEY.
           READ IX-FILE INVALID KEY DISPLAY "BAD READ 2".
           MOVE "NEWB" TO IX-VAL.
           REWRITE IX-REC INVALID KEY DISPLAY "BAD REWRITE".
           DISPLAY "RW-STATUS=" IX-STATUS.
           MOVE "ZZZZ" TO IX-VAL.
           MOVE "K002" TO IX-KEY.
           READ IX-FILE INVALID KEY DISPLAY "BAD READ 2".
           DISPLAY "SAME-OPEN=" IX-REC.
           MOVE "K001" TO IX-KEY.
           READ IX-FILE INVALID KEY DISPLAY "BAD READ 1".
           DISPLAY "REC1=" IX-REC.
           MOVE "K003" TO IX-KEY.
           READ IX-FILE INVALID KEY DISPLAY "BAD READ 3".
           DISPLAY "REC3=" IX-REC.
           CLOSE IX-FILE.
       P-CHECK.
           OPEN INPUT IX-FILE.
           MOVE "K002" TO IX-KEY.
           READ IX-FILE INVALID KEY DISPLAY "BAD READ 2".
           DISPLAY "REOPEN=" IX-REC.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF2703.
      *>--- test
      *> id: 1985-SR-IX_4_6_3-1
      *> rules: [1985-SR-IX.4.6.3-1]
      *> portable: unverified
      *>---
      *> §1985:IX.4.6.3 SR1 (THE REWRITE STATEMENT). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO DISK1
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05 IKEY  PIC X(4).
           05 IDATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O IFILE.
           MOVE "0001" TO IKEY.
           REWRITE IREC FROM IREC
               INVALID KEY DISPLAY "INVALID".
           CLOSE IFILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IX_4_6_3-3
      *> rules: [1985-SR-IX.4.6.3-3]
      *> portable: unverified
      *>---
      *> §1985:IX.4.6.3 SR3 (THE REWRITE STATEMENT). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6826 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RWTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT F ASSIGN TO IXFILE
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS RANDOM
000900         RECORD KEY IS R-KEY.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  F LABEL RECORDS ARE STANDARD.
001300 01  R.
001400     05 R-KEY  PIC X(4).
001500     05 R-DATA PIC X(10).
001600 PROCEDURE DIVISION.
001700 P1.
001800     OPEN I-O F.
001900     MOVE "0001" TO R-KEY.
002000     REWRITE R.
002100     CLOSE F.
002200     STOP RUN.
