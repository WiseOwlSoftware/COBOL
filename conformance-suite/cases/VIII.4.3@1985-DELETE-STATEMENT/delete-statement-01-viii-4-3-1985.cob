      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_4_3_2
      *> rules: [1985-FMT-VIII.4.3.2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.3.2 (THE DELETE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "REC1" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAIL".
           MOVE 2 TO WS-KEY.
           MOVE "REC2" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAIL".
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 2 TO WS-KEY.
           DELETE REL-FILE RECORD
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY "DELETED"
           END-DELETE.
           DELETE REL-FILE RECORD
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY "DELETED"
           END-DELETE.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM DELTST.
      *>--- test
      *> id: pb5933-delete-sequential-file-85
      *> rules: [1985-FMT-VIII.4.3.2]
      *> portable: unverified
      *>---
      *> A refusal at 85 that names its 1985 ground (kb/Work PB5933).
      *> COBOL-85 is built of modules, and the statements of the
      *> sequential I-O module are CLOSE, OPEN, READ, REWRITE, USE and
      *> WRITE (§1985:VII.1.2, "the Sequential I-O level 2 provides
      *> full capabilities for the CLOSE, OPEN, READ, REWRITE, USE,
      *> and WRITE statements"); "DELETE file-name-1 RECORD" belongs to
      *> the relative and indexed modules (§1985:VIII.4.3.2,
      *> §1985:IX.4.3.2). Each cite.py --check OK. F is a sequential
      *> file, so WiseOwl refuses the DELETE with COBOL0865, and its
      *> message at 85 quotes §1985:VII.1.2 where it once quoted the
      *> 2023 rule (§2023:14.9.10.3 SR1, l1-delete-record-sequential-
      *> organization).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5933A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5933a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX.
       PROCEDURE DIVISION.
       P0.
           OPEN I-O F.
           DELETE F RECORD
               INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: g85_bf30_03
      *> rules: [1985-GR-VIII.4.3.4-1, 1985-GR-VIII.4.3.4-5, 1985-GR-VIII.4.3.4-6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> Relative I-O DELETE (§1985:VIII.4.3).
      *> §1985:VIII.4.3.4 GR1 - the file "must be open in the I-O mode
      *> at the time of the execution of this statement".  Every DEL
      *> line below is the statement succeeding in the I-O mode (00).
      *> D49, the program's LAST I-O statement: a DELETE on F open INPUT
      *> is status 49 (§1985:VIII.1.3.4, "a file not open in the I-O
      *> mode"), not an invalid key (no D49-IK line), so the USE
      *> procedure on F runs (§1985:VIII.1.3.5 GRL2.1, §1985:VIII.4.8.4
      *> GR5a) with the status already set (§1985:VIII.1.3.4) and
      *> displays it.  What happens after a critical status is the
      *> implementor's (§1985:VIII.4.8.4 GR6), so nothing follows but
      *> STOP RUN and no line depends on it.
      *> §1985:VIII.4.3.4 GR5 - DELETE "does not affect the content of
      *> the record area" nor the DEPENDING ON item (WL): sentinels no
      *> record holds are stored before each DELETE and must survive
      *> it, after a success (DEL1, DEL3) and after an invalid key
      *> (DEL9, status 23: no record 9, §1985:VIII.4.3.4 GR3).  The "]"
      *> pins all 8 characters of the area.
      *> §1985:VIII.4.3.4 GR6 - "The file position indicator is not
      *> affected by the execution of a DELETE statement."  The
      *> indicator is observed through the record the next READ NEXT
      *> selects (§1985:VIII.4.5.4 GR4d: the first record greater than
      *> the indicator).  DEL1 removes record 1 while the indicator is
      *> 2: RN3 must be record 3 (a DELETE that set the indicator from
      *> the key would give record 2).  DEL3 removes the record AT the
      *> indicator: RN4 must be record 4 (an invalidated indicator
      *> gives 46).  The invalid DEL9 must not move it either: RN5.
      *> Leg Q repeats GR5 and GR6 in sequential access: the DELETE
      *> removes the record last read (Q002) and the next READ is Q003.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3003.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85bf3003f.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS KF
               FILE STATUS IS FS.
           SELECT Q ASSIGN TO "g85bf3003q.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS QS.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON WL.
       01 F-REC PIC X(8).
       FD Q.
       01 Q-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 QS PIC XX.
       01 KF PIC 9(4).
       01 WL PIC 9(2).
       01  KF-E PIC ZZZ9.
       01  WL-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-PARA.
           DISPLAY "D49=" FS.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE 8 TO WL.
           MOVE 1 TO KF.
           MOVE "REC1AAAA" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "W1-IK".
           MOVE 2 TO KF.
           MOVE "REC2BBBB" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "W2-IK".
           MOVE 3 TO KF.
           MOVE "REC3CCCC" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "W3-IK".
           MOVE 4 TO KF.
           MOVE "REC4DDDD" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "W4-IK".
           MOVE 5 TO KF.
           MOVE "REC5EEEE" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "W5-IK".
           CLOSE F.
           OPEN I-O F.
           MOVE 1 TO KF.
           READ F INVALID KEY DISPLAY "R1-IK".
           DISPLAY "R1=" FS " " F-REC.
           READ F NEXT AT END DISPLAY "RN2-ATEND".
           MOVE KF TO KF-E
           DISPLAY "RN2=" FS " " KF-E " " F-REC.
      * GR6 and GR5: delete record 1, behind the indicator (2).
           MOVE 1 TO KF.
           MOVE "SENTINL1" TO F-REC.
           MOVE 3 TO WL.
           DELETE F RECORD INVALID KEY DISPLAY "DEL1-IK".
           MOVE WL TO WL-E
           DISPLAY "DEL1=" FS " " F-REC "] " WL-E.
           READ F NEXT AT END DISPLAY "RN3-ATEND".
           MOVE KF TO KF-E
           DISPLAY "RN3=" FS " " KF-E " " F-REC.
      * GR6 and GR5: delete record 3, the one at the indicator.
           MOVE 3 TO KF.
           MOVE "SENTINL2" TO F-REC.
           MOVE 5 TO WL.
           DELETE F RECORD INVALID KEY DISPLAY "DEL3-IK".
           MOVE WL TO WL-E
           DISPLAY "DEL3=" FS " " F-REC "] " WL-E.
           READ F NEXT AT END DISPLAY "RN4-ATEND".
           MOVE KF TO KF-E
           DISPLAY "RN4=" FS " " KF-E " " F-REC.
      * GR5 and GR6 after an unsuccessful DELETE (invalid key).
           MOVE 9 TO KF.
           MOVE "SENTINL3" TO F-REC.
           MOVE 6 TO WL.
           DELETE F RECORD INVALID KEY DISPLAY "IK9=" FS.
           MOVE WL TO WL-E
           DISPLAY "DEL9=" F-REC "] " WL-E.
           READ F NEXT AT END DISPLAY "RN5-ATEND".
           MOVE KF TO KF-E
           DISPLAY "RN5=" FS " " KF-E " " F-REC.
           READ F NEXT AT END DISPLAY "END=" FS.
           CLOSE F.
      * Sequential access.
           OPEN OUTPUT Q.
           MOVE "Q001" TO Q-REC.
           WRITE Q-REC INVALID KEY DISPLAY "WQ1-IK".
           MOVE "Q002" TO Q-REC.
           WRITE Q-REC INVALID KEY DISPLAY "WQ2-IK".
           MOVE "Q003" TO Q-REC.
           WRITE Q-REC INVALID KEY DISPLAY "WQ3-IK".
           CLOSE Q.
           OPEN I-O Q.
           READ Q AT END DISPLAY "Q1-ATEND".
           READ Q AT END DISPLAY "Q2-ATEND".
           DISPLAY "QR2=" QS " " Q-REC.
           MOVE "QSNT" TO Q-REC.
           DELETE Q RECORD.
           DISPLAY "QDEL=" QS " " Q-REC.
           READ Q AT END DISPLAY "Q3-ATEND".
           DISPLAY "QR3=" QS " " Q-REC.
           CLOSE Q.
      * GR1: not open in the I-O mode.  The last I-O statement.
           OPEN INPUT F.
           MOVE 1 TO KF.
           DELETE F RECORD INVALID KEY DISPLAY "D49-IK".
           EXIT PROGRAM.
       END PROGRAM G85BF3003.
      *>--- test
      *> id: g85_bf30_03-use-85
      *> rules: [1985-GR-VIII.4.3.4-1, 1985-GR-VIII.4.3.4-5, 1985-GR-VIII.4.3.4-6]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of g85_bf30_03: its one critical status (49, the last I-O statement) is displayed
      *> by the USE procedure of F, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the
      *> implementor). Every earlier status is successful or an invalid key condition with its INVALID KEY phrase.
      *> Relative I-O DELETE (§1985:VIII.4.3).
      *> §1985:VIII.4.3.4 GR1 - the file "must be open in the I-O mode
      *> at the time of the execution of this statement".  Every DEL
      *> line below is the statement succeeding in the I-O mode (00).
      *> D49, the program's LAST I-O statement: a DELETE on F open INPUT, of record 2, which exists (an absent record would make 23 apply too, §1985:VIII.1.3.4 p5),
      *> is status 49 (§1985:VIII.1.3.4, "a file not open in the I-O
      *> mode"), not an invalid key (no D49-IK line), so the USE
      *> procedure on F runs (§1985:VIII.1.3.5 GRL2.1, §1985:VIII.4.8.4
      *> GR5a) with the status already set (§1985:VIII.1.3.4) and
      *> displays it.  What happens after a critical status is the
      *> implementor's (§1985:VIII.4.8.4 GR6), so nothing follows but
      *> STOP RUN and no line depends on it.
      *> §1985:VIII.4.3.4 GR5 - DELETE "does not affect the content of
      *> the record area" nor the DEPENDING ON item (WL): sentinels no
      *> record holds are stored before each DELETE and must survive
      *> it, after a success (DEL1, DEL3) and after an invalid key
      *> (DEL9, status 23: no record 9, §1985:VIII.4.3.4 GR3).  The "]"
      *> pins all 8 characters of the area.
      *> §1985:VIII.4.3.4 GR6 - "The file position indicator is not
      *> affected by the execution of a DELETE statement."  The
      *> indicator is observed through the record the next READ NEXT
      *> selects (§1985:VIII.4.5.4 GR4d: the first record greater than
      *> the indicator).  DEL1 removes record 1 while the indicator is
      *> 2: RN3 must be record 3 (a DELETE that set the indicator from
      *> the key would give record 2).  DEL3 removes the record AT the
      *> indicator: RN4 must be record 4 (an invalidated indicator
      *> gives 46).  The invalid DEL9 must not move it either: RN5.
      *> Leg Q repeats GR5 and GR6 in sequential access: the DELETE
      *> removes the record last read (Q002) and the next READ is Q003.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B3003U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85bf3003f.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS KF
               FILE STATUS IS FS.
           SELECT Q ASSIGN TO "g85bf3003q.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS QS.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON WL.
       01 F-REC PIC X(8).
       FD Q.
       01 Q-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 QS PIC XX.
       01 KF PIC 9(4).
       01 WL PIC 9(2).
       01  KF-E PIC ZZZ9.
       01  WL-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-PARA.
           DISPLAY "D49=" FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE 8 TO WL.
           MOVE 1 TO KF.
           MOVE "REC1AAAA" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "W1-IK".
           MOVE 2 TO KF.
           MOVE "REC2BBBB" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "W2-IK".
           MOVE 3 TO KF.
           MOVE "REC3CCCC" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "W3-IK".
           MOVE 4 TO KF.
           MOVE "REC4DDDD" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "W4-IK".
           MOVE 5 TO KF.
           MOVE "REC5EEEE" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "W5-IK".
           CLOSE F.
           OPEN I-O F.
           MOVE 1 TO KF.
           READ F INVALID KEY DISPLAY "R1-IK".
           DISPLAY "R1=" FS " " F-REC.
           READ F NEXT AT END DISPLAY "RN2-ATEND".
           MOVE KF TO KF-E
           DISPLAY "RN2=" FS " " KF-E " " F-REC.
      * GR6 and GR5: delete record 1, behind the indicator (2).
           MOVE 1 TO KF.
           MOVE "SENTINL1" TO F-REC.
           MOVE 3 TO WL.
           DELETE F RECORD INVALID KEY DISPLAY "DEL1-IK".
           MOVE WL TO WL-E
           DISPLAY "DEL1=" FS " " F-REC "] " WL-E.
           READ F NEXT AT END DISPLAY "RN3-ATEND".
           MOVE KF TO KF-E
           DISPLAY "RN3=" FS " " KF-E " " F-REC.
      * GR6 and GR5: delete record 3, the one at the indicator.
           MOVE 3 TO KF.
           MOVE "SENTINL2" TO F-REC.
           MOVE 5 TO WL.
           DELETE F RECORD INVALID KEY DISPLAY "DEL3-IK".
           MOVE WL TO WL-E
           DISPLAY "DEL3=" FS " " F-REC "] " WL-E.
           READ F NEXT AT END DISPLAY "RN4-ATEND".
           MOVE KF TO KF-E
           DISPLAY "RN4=" FS " " KF-E " " F-REC.
      * GR5 and GR6 after an unsuccessful DELETE (invalid key).
           MOVE 9 TO KF.
           MOVE "SENTINL3" TO F-REC.
           MOVE 6 TO WL.
           DELETE F RECORD INVALID KEY DISPLAY "IK9=" FS.
           MOVE WL TO WL-E
           DISPLAY "DEL9=" F-REC "] " WL-E.
           READ F NEXT AT END DISPLAY "RN5-ATEND".
           MOVE KF TO KF-E
           DISPLAY "RN5=" FS " " KF-E " " F-REC.
           READ F NEXT AT END DISPLAY "END=" FS.
           CLOSE F.
      * Sequential access.
           OPEN OUTPUT Q.
           MOVE "Q001" TO Q-REC.
           WRITE Q-REC INVALID KEY DISPLAY "WQ1-IK".
           MOVE "Q002" TO Q-REC.
           WRITE Q-REC INVALID KEY DISPLAY "WQ2-IK".
           MOVE "Q003" TO Q-REC.
           WRITE Q-REC INVALID KEY DISPLAY "WQ3-IK".
           CLOSE Q.
           OPEN I-O Q.
           READ Q AT END DISPLAY "Q1-ATEND".
           READ Q AT END DISPLAY "Q2-ATEND".
           DISPLAY "QR2=" QS " " Q-REC.
           MOVE "QSNT" TO Q-REC.
           DELETE Q RECORD.
           DISPLAY "QDEL=" QS " " Q-REC.
           READ Q AT END DISPLAY "Q3-ATEND".
           DISPLAY "QR3=" QS " " Q-REC.
           CLOSE Q.
      * GR1: not open in the I-O mode.  The last I-O statement.
           OPEN INPUT F.
           MOVE 2 TO KF.
           DELETE F RECORD INVALID KEY DISPLAY "D49-IK".
           STOP RUN.
      *>--- test
      *> id: g85_f23_02
      *> rules: [1985-GR-VIII.4.3.4-2, 1985-GR-VIII.4.3.4-7]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.3.4 GR2 - sequential access: a successful READ
      *> (BBB) precedes DELETE, and DELETE removes the record that READ
      *> accessed; the re-read shows AAA, CCC, then at end (10). Fails if
      *> DELETE removes another record (AAA or CCC) or none.
      *> §1985:VIII.4.3.4 GR7 - DELETE updates the I-O status: FS is
      *> set to 99 first and must read 00 (§1985:VIII.1.3.4) after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2302.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO F2302REL
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "AAA" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE "BBB" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "W2 INVALID".
           MOVE "CCC" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "W3 INVALID".
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           READ REL-FILE AT END DISPLAY "R1 AT END".
           DISPLAY "R1 " FS " " REL-REC.
           READ REL-FILE AT END DISPLAY "R2 AT END".
           DISPLAY "R2 " FS " " REL-REC.
           MOVE "99" TO FS.
           DELETE REL-FILE RECORD.
           DISPLAY "DEL " FS.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE AT END DISPLAY "S1 AT END".
           DISPLAY "S1 " FS " " REL-REC.
           READ REL-FILE AT END DISPLAY "S2 AT END".
           DISPLAY "S2 " FS " " REL-REC.
           READ REL-FILE AT END DISPLAY "S3 AT END".
           DISPLAY "S3 " FS.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F2302.
      *>--- test
      *> id: g85_f23_03
      *> rules: [1985-GR-VIII.4.3.4-3, 1985-GR-VIII.4.3.4-7]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.3.4 GR3 - random (RND-FILE) and dynamic (DYN-FILE)
      *> access: DELETE removes the record whose relative record number
      *> is in the relative key (2 of 1-3; 1 of 1-2); a key naming no
      *> record (2 again, 5) is the invalid key condition. Fails if
      *> another record goes, or a missing key does not take INVALID KEY.
      *> §1985:VIII.4.3.4 GR7 - FS is set to 99 before each DELETE and
      *> must read 00 after a success, 23 after an invalid key
      *> (§1985:VIII.1.3.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2303.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RND-FILE ASSIGN TO F2303RND
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RND-KEY
               FILE STATUS IS FS.
           SELECT DYN-FILE ASSIGN TO F2303DYN
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS DYN-KEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RND-FILE
           LABEL RECORDS ARE STANDARD.
       01  RND-REC PIC X(5).
       FD  DYN-FILE
           LABEL RECORDS ARE STANDARD.
       01  DYN-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  RND-KEY PIC 9(4).
       01  DYN-KEY PIC 9(4).
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RND-FILE.
           MOVE 1 TO RND-KEY.
           MOVE "ONE" TO RND-REC.
           WRITE RND-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE 2 TO RND-KEY.
           MOVE "TWO" TO RND-REC.
           WRITE RND-REC INVALID KEY DISPLAY "W2 INVALID".
           MOVE 3 TO RND-KEY.
           MOVE "THREE" TO RND-REC.
           WRITE RND-REC INVALID KEY DISPLAY "W3 INVALID".
           CLOSE RND-FILE.
           OPEN I-O RND-FILE.
           MOVE 2 TO RND-KEY.
           MOVE "99" TO FS.
           DELETE RND-FILE RECORD
               INVALID KEY DISPLAY "D2 INVALID"
               NOT INVALID KEY DISPLAY "D2 DELETED"
           END-DELETE.
           DISPLAY "D2 " FS.
           MOVE "99" TO FS.
           DELETE RND-FILE RECORD
               INVALID KEY DISPLAY "D2 AGAIN INVALID"
               NOT INVALID KEY DISPLAY "D2 AGAIN DELETED"
           END-DELETE.
           DISPLAY "D2 AGAIN " FS.
           MOVE 5 TO RND-KEY.
           MOVE "99" TO FS.
           DELETE RND-FILE RECORD
               INVALID KEY DISPLAY "D5 INVALID"
               NOT INVALID KEY DISPLAY "D5 DELETED"
           END-DELETE.
           DISPLAY "D5 " FS.
           MOVE 1 TO RND-KEY.
           READ RND-FILE INVALID KEY DISPLAY "R1 INVALID".
           DISPLAY "R1 " FS " " RND-REC "|".
           MOVE 3 TO RND-KEY.
           READ RND-FILE INVALID KEY DISPLAY "R3 INVALID".
           DISPLAY "R3 " FS " " RND-REC "|".
           MOVE 2 TO RND-KEY.
           READ RND-FILE INVALID KEY DISPLAY "R2 INVALID".
           DISPLAY "R2 " FS.
           CLOSE RND-FILE.
           OPEN OUTPUT DYN-FILE.
           MOVE 1 TO DYN-KEY.
           MOVE "UNO" TO DYN-REC.
           WRITE DYN-REC INVALID KEY DISPLAY "V1 INVALID".
           MOVE 2 TO DYN-KEY.
           MOVE "DOS" TO DYN-REC.
           WRITE DYN-REC INVALID KEY DISPLAY "V2 INVALID".
           CLOSE DYN-FILE.
           OPEN I-O DYN-FILE.
           MOVE 1 TO DYN-KEY.
           MOVE "99" TO FS.
           DELETE DYN-FILE RECORD
               INVALID KEY DISPLAY "E1 INVALID"
               NOT INVALID KEY DISPLAY "E1 DELETED"
           END-DELETE.
           DISPLAY "E1 " FS.
           MOVE 1 TO DYN-KEY.
           READ DYN-FILE INVALID KEY DISPLAY "Q1 INVALID".
           DISPLAY "Q1 " FS.
           MOVE 2 TO DYN-KEY.
           READ DYN-FILE INVALID KEY DISPLAY "Q2 INVALID".
           DISPLAY "Q2 " FS " " DYN-REC "|".
           CLOSE DYN-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F2303.
      *>--- test
      *> id: g85_bf31_01
      *> rules: [1985-GR-VIII.4.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.3.4 GR4 - after a successful DELETE the record
      *> "has been logically removed from the file and can no longer be
      *> accessed" (relative file, dynamic access). Records 1,2,3
      *> written; DELETE with RKEY=2 (GR3: the record identified by the
      *> relative key) -> NOT INVALID KEY, status 00. Then every access
      *> path to record 2 must fail: a random READ of 2 takes INVALID
      *> KEY with status 23 (§1985:VIII.1.3.4: "An attempt is made to
      *> randomly access a record that does not exist in the file"); a
      *> second DELETE of 2 takes INVALID KEY (GR3: "If the file does
      *> not contain the record specified by the key, the invalid key
      *> condition exists"); record 3 is untouched; a sequential pass
      *> after CLOSE/OPEN INPUT returns REC01, REC03, then AT END. Each
      *> leg fails if the delete is not applied, is applied to the
      *> wrong record, or does not persist past CLOSE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3101.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "g85bf3101.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RKEY
               FILE STATUS IS RST.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       77  RKEY PIC 9(4).
       77  RST  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE 1 TO RKEY.
           MOVE "REC01" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE1 FAIL".
           MOVE 2 TO RKEY.
           MOVE "REC02" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE2 FAIL".
           MOVE 3 TO RKEY.
           MOVE "REC03" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE3 FAIL".
           CLOSE RFILE.
           OPEN I-O RFILE.
           MOVE 2 TO RKEY.
           DELETE RFILE RECORD
               INVALID KEY DISPLAY "DEL2 INVALID"
               NOT INVALID KEY DISPLAY "DEL2 OK"
           END-DELETE.
           DISPLAY "DEL2 ST=" RST.
           MOVE 2 TO RKEY.
           READ RFILE
               INVALID KEY DISPLAY "READ2 INVALID"
               NOT INVALID KEY DISPLAY "READ2 FOUND " RREC
           END-READ.
           DISPLAY "READ2 ST=" RST.
           MOVE 2 TO RKEY.
           DELETE RFILE RECORD
               INVALID KEY DISPLAY "DEL2 AGAIN INVALID"
               NOT INVALID KEY DISPLAY "DEL2 AGAIN OK"
           END-DELETE.
           MOVE 3 TO RKEY.
           READ RFILE
               INVALID KEY DISPLAY "READ3 INVALID"
               NOT INVALID KEY DISPLAY "READ3 FOUND " RREC
           END-READ.
           CLOSE RFILE.
           OPEN INPUT RFILE.
           PERFORM 3 TIMES
               READ RFILE NEXT RECORD
                   AT END DISPLAY "SEQ END"
                   NOT AT END DISPLAY "SEQ " RREC
               END-READ
           END-PERFORM.
           CLOSE RFILE.
           EXIT PROGRAM.
       END PROGRAM G85BF3101.
      *>--- test
      *> id: g85_f21_02
      *> rules: [1985-GR-VIII.4.3.4-9]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.3.4 GR9 - "The END-DELETE phrase delimits the
      *> scope of the DELETE statement": a relative file in random
      *> access mode. In each IF the DISPLAY after END-DELETE is outside
      *> the DELETE. Leg 1 deletes record 2 successfully; without the
      *> delimiting its DISPLAY would belong to INVALID KEY and not run.
      *> Leg 2 deletes record 2 again, which no longer exists, so the
      *> invalid key condition exists (GR3, status 23); without the
      *> delimiting its DISPLAY would belong to NOT INVALID KEY and not
      *> run. R2 and R3 show that only record 2 was removed (GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2102.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "G85F2102.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-RK
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF
           LABEL RECORDS ARE STANDARD.
       01  RELF-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-RK PIC 9(4).
       01  WS-FLAG PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RELF.
           MOVE 1 TO WS-RK.
           MOVE "AAA" TO RELF-REC.
           WRITE RELF-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE 2 TO WS-RK.
           MOVE "BBB" TO RELF-REC.
           WRITE RELF-REC INVALID KEY DISPLAY "W2 INVALID".
           MOVE 3 TO WS-RK.
           MOVE "CCC" TO RELF-REC.
           WRITE RELF-REC INVALID KEY DISPLAY "W3 INVALID".
           CLOSE RELF.
           OPEN I-O RELF.
           MOVE 2 TO WS-RK.
           IF WS-FLAG = 1
               DELETE RELF RECORD
                   INVALID KEY DISPLAY "D1 INVALID " WS-STAT
               END-DELETE
               DISPLAY "AFTER END-DELETE 1 " WS-STAT
           END-IF.
           IF WS-FLAG = 1
               DELETE RELF RECORD
                   INVALID KEY DISPLAY "D2 INVALID " WS-STAT
                   NOT INVALID KEY DISPLAY "D2 DELETED"
               END-DELETE
               DISPLAY "AFTER END-DELETE 2 " WS-STAT
           END-IF.
           MOVE 2 TO WS-RK.
           READ RELF
               INVALID KEY DISPLAY "R2 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "R2 FOUND"
           END-READ.
           MOVE 3 TO WS-RK.
           READ RELF
               INVALID KEY DISPLAY "R3 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "R3 " RELF-REC
           END-READ.
           CLOSE RELF.
           EXIT PROGRAM.
       END PROGRAM G85F2102.
      *>--- test
      *> id: 1985-SR-VIII_4_3_3-2
      *> rules: [1985-SR-VIII.4.3.3-2]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.3.3 SR2 (THE DELETE STATEMENT). A refusal: the
      *> rule forbids line 20 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6826 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO DISK
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  RKEY PIC 9(4).
       PROCEDURE DIVISION.
       P1.
           OPEN I-O RFILE.
           MOVE 1 TO RKEY.
           DELETE RFILE.
           CLOSE RFILE.
           STOP RUN.
