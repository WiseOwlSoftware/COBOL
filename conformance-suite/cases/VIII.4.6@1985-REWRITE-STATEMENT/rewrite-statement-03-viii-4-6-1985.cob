      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf26_03
      *> rules: [1985-GR-VIII.4.6.4-8, 1985-GR-VIII.4.6.4-13]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.6.4 GR13 - in the random access mode REWRITE
      *> replaces the record the relative key names, with no READ
      *> before it (RD1 shows UNO-01, RD2 shows TWO-02 untouched); for
      *> an absent record the invalid key condition exists (RW5 INV
      *> 23), the update does not take place (RD5 INV 23) and the
      *> record area is unaffected (AREA CINCO5).
      *> §1985:VIII.4.6.4 GR8 - every REWRITE updates the I-O status:
      *> 99 planted before each leg becomes 00 (RW1), 23 (RW5) and,
      *> with the file open INPUT, 49 (§1985:VIII.1.3.4, I-O Status =
      *> 49), which runs the USE procedure; WiseOwl COBOL continues
      *> after the critical status (docs/conformance/3.5, PB5591).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2603.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "bf2603.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       REL-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-FILE.
       REL-ERR-1.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "ONE-01" TO REL-REC.
           WRITE REL-REC.
           MOVE 2 TO WS-KEY.
           MOVE "TWO-02" TO REL-REC.
           WRITE REL-REC.
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "UNO-01" TO REL-REC.
           MOVE "99" TO WS-STAT.
           REWRITE REL-REC
               INVALID KEY DISPLAY "RW1 INV " WS-STAT
               NOT INVALID KEY DISPLAY "RW1 OK " WS-STAT
           END-REWRITE.
           MOVE 5 TO WS-KEY.
           MOVE "CINCO5" TO REL-REC.
           MOVE "99" TO WS-STAT.
           REWRITE REL-REC
               INVALID KEY DISPLAY "RW5 INV " WS-STAT
               NOT INVALID KEY DISPLAY "RW5 OK " WS-STAT
           END-REWRITE.
           DISPLAY "AREA " REL-REC.
           READ REL-FILE INVALID KEY DISPLAY "RD5 INV " WS-STAT.
           MOVE 1 TO WS-KEY.
           READ REL-FILE INVALID KEY DISPLAY "RD1 INV " WS-STAT.
           DISPLAY "RD1 " REL-REC.
           MOVE 2 TO WS-KEY.
           READ REL-FILE INVALID KEY DISPLAY "RD2 INV " WS-STAT.
           DISPLAY "RD2 " REL-REC.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           REWRITE REL-REC.
           DISPLAY "RW-IN " WS-STAT.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF2603.
      *>--- test
      *> id: g85_bf27_02
      *> rules: [1985-GR-VIII.4.6.4-9]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.6.4 GR9 - "The execution of the REWRITE statement
      *> releases a logical record to the operating system." A relative
      *> file in random access mode: record 2 is read and REWRITTEN,
      *> the record area is overwritten, and record 2 is read again
      *> while the file is STILL OPEN, then once more after a CLOSE.
      *> DERIVATION.
      *>  RW-STATUS=00: a successful REWRITE (GR8 updates the I-O
      *>   status; VIII.1.3.4 successful completion is 00).
      *>  SAME-OPEN=NEWB: §1985:VIII.4.5.4 GR15, a format 2 READ makes
      *>   available the record whose relative record number equals the
      *>   relative key; GR9 released NEWB at the REWRITE, so the file
      *>   already holds it - not BBBB (no release) and not ZZZZ (the
      *>   record area moved after the REWRITE was never released).
      *>  REC1/REC3: the neighbours are untouched (AAAA, CCCC).
      *>  REOPEN=NEWB: the released record persists in the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2702.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL-FILE ASSIGN TO "g85bf2702.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RL-KEY
               FILE STATUS IS RL-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  RL-FILE.
       01  RL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  RL-STATUS PIC XX VALUE "??".
       01  RL-KEY PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       P-CREATE.
           OPEN OUTPUT RL-FILE.
           MOVE 1 TO RL-KEY.
           MOVE "AAAA" TO RL-REC.
           WRITE RL-REC INVALID KEY DISPLAY "BAD WRITE 1".
           MOVE 2 TO RL-KEY.
           MOVE "BBBB" TO RL-REC.
           WRITE RL-REC INVALID KEY DISPLAY "BAD WRITE 2".
           MOVE 3 TO RL-KEY.
           MOVE "CCCC" TO RL-REC.
           WRITE RL-REC INVALID KEY DISPLAY "BAD WRITE 3".
           CLOSE RL-FILE.
       P-REWRITE.
           OPEN I-O RL-FILE.
           MOVE 2 TO RL-KEY.
           READ RL-FILE INVALID KEY DISPLAY "BAD READ 2".
           MOVE "NEWB" TO RL-REC.
           REWRITE RL-REC INVALID KEY DISPLAY "BAD REWRITE".
           DISPLAY "RW-STATUS=" RL-STATUS.
           MOVE "ZZZZ" TO RL-REC.
           MOVE 2 TO RL-KEY.
           READ RL-FILE INVALID KEY DISPLAY "BAD READ 2".
           DISPLAY "SAME-OPEN=" RL-REC.
           MOVE 1 TO RL-KEY.
           READ RL-FILE INVALID KEY DISPLAY "BAD READ 1".
           DISPLAY "REC1=" RL-REC.
           MOVE 3 TO RL-KEY.
           READ RL-FILE INVALID KEY DISPLAY "BAD READ 3".
           DISPLAY "REC3=" RL-REC.
           CLOSE RL-FILE.
       P-CHECK.
           OPEN INPUT RL-FILE.
           MOVE 2 TO RL-KEY.
           READ RL-FILE INVALID KEY DISPLAY "BAD READ 2".
           DISPLAY "REOPEN=" RL-REC.
           CLOSE RL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF2702.
      *>--- test
      *> id: 1985-SR-VIII_4_6_3-1
      *> rules: [1985-SR-VIII.4.6.3-1]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.6.3 SR1 (THE REWRITE STATEMENT). A refusal: the
      *> rule forbids line 19 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6827 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RWTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT REL-FILE ASSIGN TO DISK1
000700         ORGANIZATION IS RELATIVE
000800         ACCESS MODE IS SEQUENTIAL.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  REL-FILE LABEL RECORDS ARE STANDARD.
001200 01  REL-REC PIC X(10).
001300 WORKING-STORAGE SECTION.
001400 01  WS-REC PIC X(10).
001500 PROCEDURE DIVISION.
001600 MAIN-PARA.
001700     OPEN I-O REL-FILE.
001800     READ REL-FILE AT END GO TO DONE-PARA.
001900     REWRITE REL-REC FROM REL-REC.
002000 DONE-PARA.
002100     CLOSE REL-FILE.
002200     STOP RUN.
      *>--- test
      *> id: pb5486-rewrite-from-function-cites-1985
      *> rules: [1985-SR-VIII.4.6.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5486: 1985 states the FROM function rule.
      *> §1985:VIII.4.6.3 SR1 (as amended by X3.23a-1989): "If
      *> identifier-1 is a function-identifier, it must reference an
      *> alphanumeric function." The REWRITE of a relative file FROM
      *> the integer function LENGTH is refused COBOL1914 at 85,
      *> citing the relative module's rule, not the 2023 SR9 wording.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5486R1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5486R1.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       P1.
           OPEN I-O F1.
           READ F1 INVALID KEY CONTINUE END-READ.
           REWRITE R1 FROM FUNCTION LENGTH("AB")
               INVALID KEY CONTINUE
           END-REWRITE.
           CLOSE F1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VIII_4_6_3-4
      *> rules: [1985-SR-VIII.4.6.3-4]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.6.3 SR4 (THE REWRITE STATEMENT). A refusal: the
      *> rule forbids line 21 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6826 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RWTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT REL-FILE ASSIGN TO RELFILE
000700         ORGANIZATION IS RELATIVE
000800         ACCESS MODE IS RANDOM
000900         RELATIVE KEY IS REL-KEY.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  REL-FILE LABEL RECORDS ARE STANDARD.
001300 01  REL-REC PIC X(10).
001400 WORKING-STORAGE SECTION.
001500 01  REL-KEY PIC 9(4).
001600 PROCEDURE DIVISION.
001700 MAIN-PARA.
001800     OPEN I-O REL-FILE.
001900     MOVE 1 TO REL-KEY.
002000     MOVE "ABC" TO REL-REC.
002100     REWRITE REL-REC.
002200     CLOSE REL-FILE.
002300     STOP RUN.
