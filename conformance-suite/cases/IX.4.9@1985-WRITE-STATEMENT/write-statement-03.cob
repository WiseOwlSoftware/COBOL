      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_4_9_4-3
      *> rules: [1985-GR-IX.4.9.4-3]
      *> accept: [85]
      *>---
      *> §1985:IX.4.9.4 GR3 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS R-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  R.
           05  R-KEY  PIC X(4).
           05  R-DATA PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-SRC PIC X(10) VALUE "K001ABCDEF".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IFILE.
           MOVE ALL "Z" TO R.
           WRITE R FROM WS-SRC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IFILE.
           OPEN INPUT IFILE.
           MOVE "K001" TO R-KEY.
           READ IFILE
               INVALID KEY DISPLAY "READ FAILED".
           DISPLAY "[" R-DATA "]".
           CLOSE IFILE.
           EXIT PROGRAM.
       END PROGRAM WRFROM.
      *>--- test
      *> id: 1985-GR-IX_4_9_4-4
      *> rules: [1985-GR-IX.4.9.4-4]
      *> accept: [85]
      *>---
      *> §1985:IX.4.9.4 GR4 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IREC-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05 IREC-KEY  PIC X(4).
           05 IREC-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05 WS-KEY  PIC X(4) VALUE "K001".
           05 WS-DATA PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           WRITE IREC FROM WS-REC
               INVALID KEY DISPLAY "INVALID KEY".
           CLOSE IFILE.
           DISPLAY WS-REC.
           EXIT PROGRAM.
       END PROGRAM WRTFROM.
      *>--- test
      *> id: g85_f22_07
      *> rules: [1985-GR-IX.4.9.4-7, 1985-GR-IX.4.9.4-11]
      *> accept: [85]
      *>---
      *> §1985:IX.4.9.4 GR7 - WRITE releases a logical record to the
      *> operating system (all three records are read back).
      *> §1985:IX.4.9.4 GR11 - the MSCS uses the contents of the
      *> record keys so that a record may later be accessed by any
      *> of its record keys: records are reached by the prime key
      *> and by the alternate key, and a sequential pass on the
      *> alternate key returns alternate-key order. A leg fails if
      *> a record is lost or a key does not reach its record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2207.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G85F2207.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS AK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD.
       01  R.
           05  PK PIC X(3).
           05  AK PIC X(3).
           05  D  PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "K02" TO PK. MOVE "ZZZ" TO AK. MOVE "TWO " TO D.
           WRITE R INVALID KEY DISPLAY "INVALID K02".
           MOVE "K01" TO PK. MOVE "MMM" TO AK. MOVE "ONE " TO D.
           WRITE R INVALID KEY DISPLAY "INVALID K01".
           MOVE "K03" TO PK. MOVE "AAA" TO AK. MOVE "THRE" TO D.
           WRITE R INVALID KEY DISPLAY "INVALID K03".
           DISPLAY "WRITE " FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE "K01" TO PK.
           READ F INVALID KEY DISPLAY "NO K01".
           DISPLAY "PK K01 " AK " " D.
           MOVE "ZZZ" TO AK.
           READ F KEY IS AK INVALID KEY DISPLAY "NO ZZZ".
           DISPLAY "AK ZZZ " PK " " D.
           MOVE "AAA" TO AK.
           READ F KEY IS AK INVALID KEY DISPLAY "NO AAA".
           DISPLAY "AK AAA " PK " " D.
           MOVE LOW-VALUES TO AK.
           START F KEY IS NOT LESS THAN AK
               INVALID KEY DISPLAY "NO START".
       P2.
           READ F NEXT RECORD AT END GO TO P3.
           DISPLAY "SEQ " AK " " PK.
           GO TO P2.
       P3.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM G85F2207.
      *>--- test
      *> id: pb1190_varying_advancing_bounds-max-indexed-use-85
      *> rules: [1985-GR-IX.4.9.4-8]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The larger-than-the-largest half of
      *> §1985:IX.4.9.4 GR8 for an indexed file; its sibling
      *> pb1190_varying_advancing_bounds-use-85 is the smaller half.
      *> GR8: "must not be larger than the largest or smaller than the
      *> smallest number of character positions allowed by the RECORD
      *> IS VARYING clause" ... "the execution of the WRITE statement
      *> is unsuccessful, the WRITE operation does not take place, the
      *> content of the record area is unaffected and the I-O status
      *> ... is set to a value indicating the cause of the condition"
      *> (44, §1985:IX.1.3.4 GRL2.5d.1). A WRITE of 12 characters (the
      *> largest the VARYING clause allows) succeeds (00); one of 13 is
      *> larger than the largest, so it is unsuccessful with 44, the
      *> one critical status of the run, shown by the USE procedure of
      *> VF with the record area unchanged. The procedure ends the run
      *> unit with STOP RUN (§1985:IX.1.3.4 p3 leaves what follows it
      *> to the implementor). The key K002 is new, so no other status
      *> (22) applies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688821.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "PB688821.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS V-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  VF
           RECORD IS VARYING IN SIZE FROM 5 TO 12 CHARACTERS
               DEPENDING ON VL.
       01  V-REC.
           05  V-KEY   PIC X(4).
           05  V-DATA  PIC X(8).
       WORKING-STORAGE SECTION.
       01  ST          PIC XX.
       01  VL          PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON VF.
       VF-ERR-P.
           DISPLAY "USE " ST " " V-REC.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-S SECTION.
       M-1.
           OPEN OUTPUT VF.
           MOVE "K001AAAAAAAA" TO V-REC.
           MOVE 12 TO VL.
           WRITE V-REC INVALID KEY DISPLAY "W1 INVALID".
           DISPLAY "W1 " ST.
           MOVE "K002DDDDDDDD" TO V-REC.
           MOVE 13 TO VL.
           WRITE V-REC.
           EXIT PROGRAM.
       END PROGRAM PB688821.
      *>--- test
      *> id: pb1190_varying_advancing_bounds-use-85
      *> rules: [1985-GR-IX.4.9.4-8]
      *> accept: [85]
      *>---
      *> §1985:IX.4.9.4 GR8: "the I-O status of the file associated
      *> with record-name-1 is set to a value indicating the cause of
      *> the condition" §1985:IX.1.3.4 p3: "any that begin with the
      *> digit 3 or 4" WRITEs of 12 and of 5 characters (the largest
      *> and the smallest the VARYING clause allows) succeed; one of 4
      *> is smaller than the smallest allowed, so it is unsuccessful
      *> with status 44 (§1985:IX.1.3.4 GRL2.5d.1) and the USE
      *> procedure sees the record area as the program left it. The
      *> file is not read back: that the WRITE did not take place can
      *> only be seen by going on past a critical status. A use-ends-
      *> run test (kb/Work PB6888): the one critical status is shown
      *> inside the USE procedure, which ends the run unit with STOP
      *> RUN, so what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688820.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "PB688820.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS V-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  VF
           RECORD IS VARYING IN SIZE FROM 5 TO 12 CHARACTERS
               DEPENDING ON VL.
       01  V-REC.
           05  V-KEY   PIC X(4).
           05  V-DATA  PIC X(8).
       WORKING-STORAGE SECTION.
       01  ST          PIC XX.
       01  VL          PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON VF.
       VF-ERR-P.
           DISPLAY "USE " ST " " V-REC.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-S SECTION.
       M-1.
           OPEN OUTPUT VF.
           MOVE "K001AAAAAAAA" TO V-REC.
           MOVE 12 TO VL.
           WRITE V-REC INVALID KEY DISPLAY "W1 INVALID".
           DISPLAY "W1 " ST.
           MOVE "K002AAAAAAAA" TO V-REC.
           MOVE 5 TO VL.
           WRITE V-REC INVALID KEY DISPLAY "W2 INVALID".
           DISPLAY "W2 " ST.
           MOVE "K003CCCCCCCC" TO V-REC.
           MOVE 4 TO VL.
           WRITE V-REC.
           EXIT PROGRAM.
       END PROGRAM PB688820.
