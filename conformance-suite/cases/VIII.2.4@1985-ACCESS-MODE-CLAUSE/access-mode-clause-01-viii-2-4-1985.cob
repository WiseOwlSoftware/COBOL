      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_2_4_2
      *> rules: [1985-FMT-VIII.2.4.2]
      *> accept: [85]
      *>---
      *> §1985:VIII.2.4.2 (THE ACCESS MODE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELACC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "RELSEQ"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS SKEY.
           SELECT RFILE ASSIGN TO "RELRAN"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKEY.
           SELECT DFILE ASSIGN TO "RELDYN"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS DKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(5).
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(5).
       FD  DFILE
           LABEL RECORDS ARE STANDARD.
       01  DREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  SKEY PIC 9(4) VALUE 0.
       01  RKEY PIC 9(4).
       01  DKEY PIC 9(4).
       01  SKEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SFILE.
           MOVE "SEQ-1" TO SREC.
           WRITE SREC INVALID KEY DISPLAY "WRITE S1 FAILED".
           MOVE "SEQ-2" TO SREC.
           WRITE SREC INVALID KEY DISPLAY "WRITE S2 FAILED".
           MOVE SKEY TO SKEY-E
           DISPLAY "SKEY " SKEY-E.
           CLOSE SFILE.
           OPEN OUTPUT RFILE.
           MOVE 3 TO RKEY.
           MOVE "THIRD" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE R3 FAILED".
           MOVE 1 TO RKEY.
           MOVE "FIRST" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE R1 FAILED".
           CLOSE RFILE.
           OPEN INPUT RFILE.
           MOVE 3 TO RKEY.
           READ RFILE INVALID KEY DISPLAY "READ R3 FAILED".
           DISPLAY RREC.
           MOVE 2 TO RKEY.
           READ RFILE INVALID KEY DISPLAY "NO RECORD 2".
           MOVE 1 TO RKEY.
           READ RFILE INVALID KEY DISPLAY "READ R1 FAILED".
           DISPLAY RREC.
           CLOSE RFILE.
           OPEN OUTPUT DFILE.
           MOVE 2 TO DKEY.
           MOVE "DYN-2" TO DREC.
           WRITE DREC INVALID KEY DISPLAY "WRITE D2 FAILED".
           MOVE 1 TO DKEY.
           MOVE "DYN-1" TO DREC.
           WRITE DREC INVALID KEY DISPLAY "WRITE D1 FAILED".
           CLOSE DFILE.
           OPEN INPUT DFILE.
           READ DFILE NEXT RECORD AT END DISPLAY "READ NEXT FAILED".
           DISPLAY DREC.
           MOVE 2 TO DKEY.
           READ DFILE INVALID KEY DISPLAY "READ D2 FAILED".
           DISPLAY DREC.
           CLOSE DFILE.
           EXIT PROGRAM.
       END PROGRAM RELACC.
      *>--- test
      *> id: g85_bf19_06
      *> rules: [1985-GR-VIII.2.4.4-1, 1985-GR-VIII.2.4.4-2]
      *> accept: [85]
      *>---
      *> §1985:VIII.2.4.4 GR1 - no ACCESS MODE clause: sequential access.
      *>   cite.py: OK §1985:VIII.2.4.4 GR1 "If the ACCESS MODE clause is
      *>   not specified, sequential access is assumed".
      *> §1985:VIII.2.4.4 GR2 - sequential access reads a relative file in
      *>   ascending relative record number of existing records.
      *>   cite.py: OK §1985:VIII.2.4.4 GR2 "the order of ascending
      *>   relative record numbers of existing records in the file".
      *> At 85 RELATIVE KEY is a phrase of the ACCESS MODE clause
      *>   (§1985:VIII.2.3.2 general format), so RL and RS, which omit the
      *>   clause, have no relative key.
      *> Derivation: RLW (ACCESS RANDOM) writes R5, R2, R9 at RRN 5, 2, 9.
      *>   RL has no ACCESS clause, so it is sequential (GR1) and a format 1
      *>   READ returns the existing records by ascending RRN (GR2): RL:R2,
      *>   RL:R5, RL:R9, then at end RL:END.
      *>   RS has no ACCESS clause: its WRITEs are sequential, the first
      *>   record getting RRN 1 and the next 2 (§1985:VIII.4.9.4 GR11 "The
      *>   first record has a relative record number of one"); RSR reads
      *>   RRN 2 then 1 at random: RS:02 W2, RS:01 W1. Lines 1-4 pin GR2
      *>   (and GR1); lines 5-6 pin GR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1906.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLW ASSIGN TO "BF1906.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKW
               FILE STATUS IS RW-ST.
           SELECT RL ASSIGN TO "BF1906.DAT"
               ORGANIZATION IS RELATIVE
               FILE STATUS IS RL-ST.
           SELECT RS ASSIGN TO "BF1906S.DAT"
               ORGANIZATION IS RELATIVE
               FILE STATUS IS RS-ST.
           SELECT RSR ASSIGN TO "BF1906S.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RSK
               FILE STATUS IS RR-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RLW.
       01  RLW-REC PIC X(2).
       FD  RL.
       01  RL-REC PIC X(2).
       FD  RS.
       01  RS-REC PIC X(2).
       FD  RSR.
       01  RSR-REC PIC X(2).
       WORKING-STORAGE SECTION.
       01  RW-ST PIC XX.
       01  RL-ST PIC XX.
       01  RS-ST PIC XX.
       01  RR-ST PIC XX.
       01  RKW PIC 99.
       01  RSK PIC 99.
       01  WS-EOF PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
      * Build the file out of order through random access.
           OPEN OUTPUT RLW.
           MOVE 5 TO RKW. MOVE "R5" TO RLW-REC.
           WRITE RLW-REC INVALID KEY DISPLAY "BAD WRITE".
           MOVE 2 TO RKW. MOVE "R2" TO RLW-REC.
           WRITE RLW-REC INVALID KEY DISPLAY "BAD WRITE".
           MOVE 9 TO RKW. MOVE "R9" TO RLW-REC.
           WRITE RLW-REC INVALID KEY DISPLAY "BAD WRITE".
           CLOSE RLW.
      * RL has no ACCESS MODE clause: sequential (GR1), and its
      * READs return the existing records by ascending RRN (GR2).
           OPEN INPUT RL.
           MOVE "N" TO WS-EOF.
           PERFORM READ-RL UNTIL WS-EOF = "Y".
           CLOSE RL.
      * RS has no ACCESS MODE clause: its WRITEs are sequential and
      * number the records 1, 2; RSR reads them back by RRN.
           OPEN OUTPUT RS.
           MOVE "W1" TO RS-REC.
           WRITE RS-REC INVALID KEY DISPLAY "BAD WRITE".
           MOVE "W2" TO RS-REC.
           WRITE RS-REC INVALID KEY DISPLAY "BAD WRITE".
           CLOSE RS.
           OPEN INPUT RSR.
           MOVE 2 TO RSK.
           READ RSR INVALID KEY DISPLAY "RS:NO 02".
           DISPLAY "RS:02 " RSR-REC.
           MOVE 1 TO RSK.
           READ RSR INVALID KEY DISPLAY "RS:NO 01".
           DISPLAY "RS:01 " RSR-REC.
           CLOSE RSR.
           EXIT PROGRAM.
       READ-RL.
           READ RL AT END
               MOVE "Y" TO WS-EOF
               DISPLAY "RL:END".
           IF WS-EOF = "N"
               DISPLAY "RL:" RL-REC.
       END PROGRAM G85BF1906.
      *>--- test
      *> id: g85_bf30_01
      *> rules: [1985-GR-VIII.2.4.4-6, 1985-GR-VIII.2.4.4-7]
      *> accept: [85]
      *>---
      *> §1985:VIII.2.4.4 GR6 - data-name-1 "is used to communicate a
      *> relative record number between the user and the mass storage
      *> control system": both directions are exercised.  User to MSCS:
      *> records are WRITTEN out of order and READ randomly by the key
      *> (§1985:VIII.4.9.4 GR11b, §1985:VIII.4.5.4 GR15), so W/RF/RG
      *> lines can only be right if the key carried the number.  MSCS
      *> to user: a READ NEXT stores the number of the record made
      *> available into the key (§1985:VIII.4.5.4 GR14), line NX.
      *> §1985:VIII.2.4.4 GR7 - the relative key of an I-O statement is
      *> "the data item referenced by data-name-1 in the ACCESS MODE
      *> clause": F and G each name their OWN key and every statement
      *> runs while the OTHER file's key holds a different number, so
      *> a statement that used the wrong key item would place or select
      *> the wrong record (RF1/RG3/RF3/RG1), and the READ NEXT of F
      *> must leave KG at 0001 (NX).
      *> IKF2 - no record 2 exists in F: the random READ is the invalid
      *> key condition (§1985:VIII.4.5.4 GR15), status 23.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3001.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85bf3001f.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS KF
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "g85bf3001g.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS KG
               FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       FD G.
       01 G-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 GS PIC XX.
       01 KF PIC 9(4).
       01 KG PIC 9(4).
       01  KF-E PIC ZZZ9.
       01  KG-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F G.
           MOVE 3 TO KF.
           MOVE 1 TO KG.
           MOVE "F003" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "WF3-IK".
           MOVE "G001" TO G-REC.
           WRITE G-REC INVALID KEY DISPLAY "WG1-IK".
           DISPLAY "W1=" FS " " GS.
           MOVE 1 TO KF.
           MOVE 3 TO KG.
           MOVE "F001" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "WF1-IK".
           MOVE "G003" TO G-REC.
           WRITE G-REC INVALID KEY DISPLAY "WG3-IK".
           DISPLAY "W2=" FS " " GS.
           CLOSE F G.
           OPEN INPUT F G.
           MOVE 1 TO KF.
           MOVE 3 TO KG.
           READ F INVALID KEY DISPLAY "RF1-IK".
           DISPLAY "RF1=" FS " " F-REC.
           READ G INVALID KEY DISPLAY "RG3-IK".
           DISPLAY "RG3=" GS " " G-REC.
           MOVE 3 TO KF.
           MOVE 1 TO KG.
           READ F INVALID KEY DISPLAY "RF3-IK".
           DISPLAY "RF3=" FS " " F-REC.
           READ G INVALID KEY DISPLAY "RG1-IK".
           DISPLAY "RG1=" GS " " G-REC.
           MOVE 2 TO KF.
           READ F INVALID KEY DISPLAY "IKF2=" FS.
      * A random READ of record 1 sets the file position indicator to
      * 1; the READ NEXT then makes record 3 available and stores 3.
           MOVE 1 TO KF.
           READ F INVALID KEY DISPLAY "RF1B-IK".
           MOVE 9999 TO KF.
           READ F NEXT AT END DISPLAY "NX-ATEND".
           MOVE KF TO KF-E
           MOVE KG TO KG-E
           DISPLAY "NX=" FS " " KF-E " " F-REC " " KG-E.
           CLOSE F G.
           EXIT PROGRAM.
       END PROGRAM G85BF3001.
      *>--- test
      *> id: pb5857-external-relative-key-other-positions-85
      *> rules: [1985-GR-VIII.2.4.4-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5857. §1985:VIII.2.4.4 GR8: for an external file
      *> connector "the RELATIVE KEY phrase in each associated file
      *> control entry must reference that same external data item in
      *> each case". An external record is storage the programs of the
      *> run unit share, so the same external data item is the same
      *> character positions of it (kb/Work PB5857's decision, the
      *> identity the RECORD KEY agreement already uses): REL-KEY is
      *> positions 1-4 of EXT-KEYS in PB5857A and 5-8 in PB5857B, two
      *> items, and the program is refused with COBOL1575. A compiler
      *> that compares the names alone accepts it, and PB5857B reads
      *> record 2 while PB5857A's key holds 3. The control is
      *> pb5857-external-relative-key-same-positions-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5857A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb5857rk.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-KEYS IS EXTERNAL.
           05  REL-KEY PIC 9(4).
           05  FILLER  PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-REL.
           MOVE 2 TO REL-KEY.
           MOVE "SECOND-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW2".
           MOVE 3 TO REL-KEY.
           MOVE "THIRD-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW3".
           CLOSE EXT-REL.
           CALL "PB5857B".
           STOP RUN.
       END PROGRAM PB5857A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5857B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb5857rk.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-KEYS IS EXTERNAL.
           05  FILLER  PIC X(4).
           05  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-REL.
           MOVE 2 TO REL-KEY.
           READ EXT-REL INVALID KEY DISPLAY "NOREC".
           DISPLAY "B[" EXT-REC "] KEYS[" EXT-KEYS "]".
           CLOSE EXT-REL.
           EXIT PROGRAM.
       END PROGRAM PB5857B.
      *>--- test
      *> id: pb5857-external-relative-key-same-positions-85
      *> rules: [1985-GR-VIII.2.4.4-8]
      *> accept: [85]
      *>---
      *> kb/Work PB5857, the control. REL-KEY is positions 1-4 of the
      *> external record EXT-KEYS in both programs, so both RELATIVE KEY
      *> phrases reference that same external data item (§1985:VIII.2.4.4
      *> GR8) and the program is accepted. PB5857C writes records 2 and
      *> 3; PB5857D opens the file INPUT, moves 2 to REL-KEY and reads
      *> record 2: "the record whose relative record number equals the
      *> file position indicator is made available" (§1985:VIII.4.5.4
      *> GR15), the indicator set from REL-KEY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5857C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb5857rc.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-KEYS IS EXTERNAL.
           05  REL-KEY PIC 9(4).
           05  FILLER  PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-REL.
           MOVE 2 TO REL-KEY.
           MOVE "SECOND-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW2".
           MOVE 3 TO REL-KEY.
           MOVE "THIRD-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW3".
           CLOSE EXT-REL.
           CALL "PB5857D".
           EXIT PROGRAM.
       END PROGRAM PB5857C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5857D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb5857rc.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-KEYS IS EXTERNAL.
           05  REL-KEY PIC 9(4).
           05  FILLER  PIC X(4).
       01  REL-KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-REL.
           MOVE 2 TO REL-KEY.
           READ EXT-REL INVALID KEY
           DISPLAY "NOREC".
           MOVE REL-KEY TO REL-KEY-E
           DISPLAY "B[" EXT-REC "] KEY[" REL-KEY-E "]".
           CLOSE EXT-REL.
           EXIT PROGRAM.
       END PROGRAM PB5857D.
