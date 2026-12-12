      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_4_5_4-5
      *> rules: [1985-GR-VII.4.5.4-5]
      *> accept: [85]
      *>---
      *> §1985:VII.4.5.4 GR5 (THE REWRITE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISKFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(10) VALUE "NEWVALUE01".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "OLDVALUE01" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN I-O F1.
           READ F1 AT END DISPLAY "EOF".
           REWRITE F1-REC FROM WS-REC.
           DISPLAY WS-REC.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM RWTEST.
      *>--- test
      *> id: w85_l1c25_rewrite_position_unaffected
      *> rules: [1985-GR-VII.4.5.4-6, 1985-GR-VIII.4.6.4-7]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1c25_rewrite_position_unaffected, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VII.4.5.4 GR6 "The file position indicator is not
      *>     affected by the execution of a REWRITE statement."
      *>   §1985:VIII.4.6.4 GR7 "The file position indicator is
      *>     not affected by the execution of a REWRITE
      *>     statement."
      *> ISO §2023:14.9.35.4 GR13 — REWRITE leaves the file position
      *> indicator where the preceding READ set it (sequential file;
      *> relative file in sequential and dynamic access).
      *> "The file position indicator in the rewrite file connector is
      *> not affected by the execution of a REWRITE statement."
      *> cite.py: OK  §2023:14.9.35.4 GR13  (General rules)
      *> cite.py: OK  §2023:14.9.35.4 GR5  (General rules) - sequential
      *>   access: the REWRITE replaces the record accessed by the READ
      *> cite.py: OK  §2023:14.9.30.4 GR21  (General rules) - c) "If the file
      *>   position indicator was established by a prior successful
      *>   READ statement, the first existing record in the physical
      *>   file whose relative key number is greater than the file
      *>   position indicator if NEXT is specified or implied" (the
      *>   relative-file and sequential-file lists state it alike);
      *>   f) the READ sets the file position indicator to the
      *>   (relative) record number of the record made available.
      *> So a following READ NEXT delivers the record after the one the
      *> last READ delivered, however the REWRITE was targeted; a
      *> REWRITE that moved the indicator to its own target would skip
      *> or repeat records.
      *> Four records AAAAA..DDDDD in each file.
      *> Derivation (each line):
      *>  SEQ: READ -> AAAAA, READ -> BBBBB (FPI=2); REWRITE 2 -> 00;
      *>       READ -> record 3: "SEQ ST=00 NEXT=CCCCC".
      *>  RSQ: relative, sequential access, same steps:
      *>       "RSQ ST=00 NEXT=CCCCC".
      *>  RDY: relative, dynamic access: READ key 1 (FPI=1); REWRITE
      *>       key 3 by RELATIVE KEY (random form) -> 00; READ NEXT ->
      *>       first record with number > 1 = record 2:
      *>       "RDY ST=00 NEXT=BBBBB". Record 3 now holds "33333".
      *>  Read-back: "SEQ2=22222", "RSQ2=22222", "RDY3=33333".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C25C85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-FILE ASSIGN TO "L1C25C1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S-ST.
           SELECT Q-FILE ASSIGN TO "L1C25C2.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS Q-ST.
           SELECT D-FILE ASSIGN TO "L1C25C3.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS D-KEY
               FILE STATUS IS D-ST.
       DATA DIVISION.
       FILE SECTION.
       FD S-FILE.
       01 S-REC PIC X(5).
       FD Q-FILE.
       01 Q-REC PIC X(5).
       FD D-FILE.
       01 D-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 S-ST  PIC XX.
       01 Q-ST  PIC XX.
       01 D-ST  PIC XX.
       01 D-KEY PIC 9(4).
       01 W-ST  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT S-FILE Q-FILE D-FILE.
           MOVE "AAAAA" TO S-REC Q-REC D-REC.
           MOVE 1 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "BBBBB" TO S-REC Q-REC D-REC.
           MOVE 2 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "CCCCC" TO S-REC Q-REC D-REC.
           MOVE 3 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "DDDDD" TO S-REC Q-REC D-REC.
           MOVE 4 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           CLOSE S-FILE Q-FILE D-FILE.
      *> Sequential organization.
           OPEN I-O S-FILE.
           READ S-FILE AT END CONTINUE END-READ
           . READ S-FILE AT END CONTINUE END-READ
           .
           MOVE "22222" TO S-REC.
           REWRITE S-REC.
           MOVE S-ST TO W-ST.
           READ S-FILE AT END CONTINUE END-READ
           .
           DISPLAY "SEQ ST=" W-ST " NEXT=" S-REC.
           CLOSE S-FILE.
      *> Relative organization, sequential access.
           OPEN I-O Q-FILE.
           READ Q-FILE AT END CONTINUE END-READ
           . READ Q-FILE AT END CONTINUE END-READ
           .
           MOVE "22222" TO Q-REC.
           REWRITE Q-REC.
           MOVE Q-ST TO W-ST.
           READ Q-FILE AT END CONTINUE END-READ
           .
           DISPLAY "RSQ ST=" W-ST " NEXT=" Q-REC.
           CLOSE Q-FILE.
      *> Relative organization, dynamic access.
           OPEN I-O D-FILE.
           MOVE 1 TO D-KEY.
           READ D-FILE INVALID KEY CONTINUE END-READ
           .
           MOVE 3 TO D-KEY.
           MOVE "33333" TO D-REC.
           REWRITE D-REC INVALID KEY CONTINUE END-REWRITE
           .
           MOVE D-ST TO W-ST.
           READ D-FILE NEXT RECORD AT END CONTINUE END-READ
           .
           DISPLAY "RDY ST=" W-ST " NEXT=" D-REC.
           CLOSE D-FILE.
      *> Read-back.
           OPEN INPUT S-FILE Q-FILE D-FILE.
           READ S-FILE AT END CONTINUE END-READ
           . READ S-FILE AT END CONTINUE END-READ
           .
           DISPLAY "SEQ2=" S-REC.
           READ Q-FILE AT END CONTINUE END-READ
           . READ Q-FILE AT END CONTINUE END-READ
           .
           DISPLAY "RSQ2=" Q-REC.
           MOVE 3 TO D-KEY.
           READ D-FILE INVALID KEY CONTINUE END-READ
           .
           DISPLAY "RDY3=" D-REC.
           CLOSE S-FILE Q-FILE D-FILE.
           EXIT PROGRAM.
       END PROGRAM L1C25C85.
      *>--- test
      *> id: g85_bf26_01
      *> rules: [1985-GR-VII.4.5.4-7]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.5.4 GR7 - every execution of a sequential REWRITE
      *> updates the file's I-O status: an unsuccessful one with no
      *> preceding READ sets 43 (§1985:VII.1.3.5, "was not a
      *> successfully executed READ statement"), a successful one
      *> overwrites a planted 99 with 00, and one on a file open INPUT
      *> sets 49 (§1985:VII.1.3.5, "not open in the I-O mode"). A
      *> leg fails if the status is left as it was or set wrongly;
      *> the reread fails if the unsuccessful REWRITE replaced data.
      *> After a critical 4x status WiseOwl COBOL continues with the
      *> next statement (docs/conformance/3.5, kb/Work PB5591).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2601.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "bf2601.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  SQ-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE " SQ-STAT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT SQ-FILE.
           MOVE "AAAAAA" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "BBBBBB" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
           OPEN I-O SQ-FILE.
      *    Leg 1: no READ precedes the REWRITE.
           MOVE "XXXXXX" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "R1 " SQ-STAT.
      *    Leg 2: a successful READ precedes it; 99 is planted.
           READ SQ-FILE.
           MOVE "CCCCCC" TO SQ-REC.
           MOVE "99" TO SQ-STAT.
           REWRITE SQ-REC.
           DISPLAY "R2 " SQ-STAT.
           CLOSE SQ-FILE.
      *    Leg 3: the file is open in the input mode.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE.
           REWRITE SQ-REC.
           DISPLAY "R3 " SQ-STAT.
           CLOSE SQ-FILE.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE.
           DISPLAY "REC1 " SQ-REC.
           READ SQ-FILE.
           DISPLAY "REC2 " SQ-REC.
           CLOSE SQ-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF2601.
      *>--- test
      *> id: g85_bf26_01-use-85
      *> rules: [1985-GR-VII.4.5.4-7]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR7: "causes the value of the I-O status of
      *> the file-name associated with record-name-1 to be updated"
      *> §1985:VII.4.5.4 GR2: "must have been a successfully executed
      *> READ statement"
      *> REWRITE updates the I-O status: a status set to 99
      *> beforehand reads 00 after a successful REWRITE; a second
      *> REWRITE with no READ between ends 43, set before the USE
      *> procedure runs.
      *> Sibling of the withdrawn g85_bf26_01 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2601U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "bf2601u.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  SQ-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE " SQ-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT SQ-FILE.
           MOVE "AAAAAA" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "BBBBBB" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
           OPEN I-O SQ-FILE.
           READ SQ-FILE.
           MOVE "CCCCCC" TO SQ-REC.
           MOVE "99" TO SQ-STAT.
           REWRITE SQ-REC.
           DISPLAY "R2 " SQ-STAT.
           MOVE "XXXXXX" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "UNREACHED".
           STOP RUN.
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
      *> main: yes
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
           STOP RUN.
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
           STOP RUN.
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
