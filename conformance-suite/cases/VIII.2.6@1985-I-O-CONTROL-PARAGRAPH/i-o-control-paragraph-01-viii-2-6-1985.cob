      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_2_6_2
      *> rules: [1985-FMT-VIII.2.6.2]
      *> accept: [85]
      *>---
      *> §1985:VIII.2.6.2 (THE I-O-CONTROL PARAGRAPH). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-A ASSIGN TO DISK
               ORGANIZATION IS RELATIVE.
           SELECT REL-B ASSIGN TO DISK
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           SAME AREA FOR REL-A REL-B.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-A LABEL RECORDS ARE STANDARD.
       01  REC-A PIC X(10).
       FD  REL-B LABEL RECORDS ARE STANDARD.
       01  REC-B PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SAME AREA OK".
           EXIT PROGRAM.
       END PROGRAM SAMEAR.
      *>--- test
      *> id: 1985-GR-VIII_2_6_1-p1
      *> rules: [1985-GR-VIII.2.6.1-p1, 1985-GR-VIII.3.2.1-p1, 1985-GR-VIII.4.2.1-p1, 1985-GR-VIII.4.3.1-p1, 1985-GR-VIII.4.4.1-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.2.6.1 p1; §1985:VIII.3.2.1 p1; §1985:VIII.4.2.1 p1;
      *> §1985:VIII.4.3.1 p1; §1985:VIII.4.4.1 p1 (THE I-O-CONTROL
      *> PARAGRAPH). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-14.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-14 probe p01: relative file at 85 -- I-O-CONTROL (RERUN
      * and SAME RECORD AREA), the FD, OPEN, DELETE, CLOSE WITH LOCK.
      * Rows: 1985-GR-VIII.2.6.1-p1 VIII.3.2.1-p1 VIII.4.2.1-p1
      *       VIII.4.3.1-p1 VIII.4.4.1-p1.  Expected output in
      *       p01_relative.out (from the 1985 text, not from a run).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P01REL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELA ASSIGN TO "S14RELA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
           SELECT RELB ASSIGN TO "S14RELB"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKB
               FILE STATUS IS FSB.
       I-O-CONTROL.
           RERUN ON SYSRR EVERY 100 RECORDS OF RELA
           SAME RECORD AREA FOR RELA RELB.
       DATA DIVISION.
       FILE SECTION.
       FD  RELA
           BLOCK CONTAINS 2 RECORDS
           RECORD CONTAINS 8 CHARACTERS
           LABEL RECORDS ARE STANDARD
           DATA RECORD IS RA.
       01  RA              PIC X(8).
       FD  RELB
           LABEL RECORDS ARE STANDARD.
       01  RB              PIC X(8).
       WORKING-STORAGE SECTION.
       01  RK              PIC 9(4).
       01  RKB             PIC 9(4).
       01  FS              PIC XX.
       01  FSB             PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RELA.
           DISPLAY "OPEN-OUT " FS.
           MOVE 1 TO RK. MOVE "REC-0001" TO RA.
           WRITE RA INVALID KEY DISPLAY "BAD W1".
           MOVE 2 TO RK. MOVE "REC-0002" TO RA.
           WRITE RA INVALID KEY DISPLAY "BAD W2".
           CLOSE RELA.
           OPEN I-O RELA.
           DISPLAY "OPEN-IO " FS.
           MOVE 1 TO RK.
           DELETE RELA INVALID KEY DISPLAY "BAD DEL".
           DISPLAY "DELETE " FS.
           MOVE 1 TO RK.
           READ RELA INVALID KEY DISPLAY "GONE " FS.
           MOVE 2 TO RK.
           READ RELA INVALID KEY DISPLAY "BAD R2".
           DISPLAY "KEPT " RA.
           OPEN OUTPUT RELB.
           MOVE 7 TO RKB. MOVE "SHARED-B" TO RB.
           DISPLAY "SAME RA " RA.
           CLOSE RELB.
           CLOSE RELA WITH LOCK.
           DISPLAY "CLOSE-LOCK " FS.
           OPEN INPUT RELA.
           DISPLAY "REOPEN " FS.
           EXIT PROGRAM.
       END PROGRAM P01REL.
      *>--- test
      *> id: 1985-GR-VIII_2_6_1-p1-use-85
      *> rules: [1985-GR-VIII.2.6.1-p1, 1985-GR-VIII.3.2.1-p1, 1985-GR-VIII.4.2.1-p1, 1985-GR-VIII.4.3.1-p1, 1985-GR-VIII.4.4.1-p1]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of 1985-GR-VIII_2_6_1-p1: the one critical status of the run (38, the OPEN of a
      *> file closed WITH LOCK, the last statement) is displayed by the USE procedure of RELA, which ends the run unit
      *> with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor). RELA's INVALID KEY phrases
      *> keep every earlier invalid key condition out of the procedure.
      *> §1985:VIII.2.6.1 p1; §1985:VIII.3.2.1 p1; §1985:VIII.4.2.1 p1;
      *> §1985:VIII.4.3.1 p1; §1985:VIII.4.4.1 p1 (THE I-O-CONTROL
      *> PARAGRAPH). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-14.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-14 probe p01: relative file at 85 -- I-O-CONTROL (RERUN
      * and SAME RECORD AREA), the FD, OPEN, DELETE, CLOSE WITH LOCK.
      * Rows: 1985-GR-VIII.2.6.1-p1 VIII.3.2.1-p1 VIII.4.2.1-p1
      *       VIII.4.3.1-p1 VIII.4.4.1-p1.  Expected output in
      *       p01_relative.out (from the 1985 text, not from a run).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P01RELU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELA ASSIGN TO "S14RELA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
           SELECT RELB ASSIGN TO "S14RELB"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKB
               FILE STATUS IS FSB.
       I-O-CONTROL.
           RERUN ON SYSRR EVERY 100 RECORDS OF RELA
           SAME RECORD AREA FOR RELA RELB.
       DATA DIVISION.
       FILE SECTION.
       FD  RELA
           BLOCK CONTAINS 2 RECORDS
           RECORD CONTAINS 8 CHARACTERS
           LABEL RECORDS ARE STANDARD
           DATA RECORD IS RA.
       01  RA              PIC X(8).
       FD  RELB
           LABEL RECORDS ARE STANDARD.
       01  RB              PIC X(8).
       WORKING-STORAGE SECTION.
       01  RK              PIC 9(4).
       01  RKB             PIC 9(4).
       01  FS              PIC XX.
       01  FSB             PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RELA-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RELA.
       RELA-ERR-PARA.
           DISPLAY "REOPEN " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RELA.
           DISPLAY "OPEN-OUT " FS.
           MOVE 1 TO RK. MOVE "REC-0001" TO RA.
           WRITE RA INVALID KEY DISPLAY "BAD W1".
           MOVE 2 TO RK. MOVE "REC-0002" TO RA.
           WRITE RA INVALID KEY DISPLAY "BAD W2".
           CLOSE RELA.
           OPEN I-O RELA.
           DISPLAY "OPEN-IO " FS.
           MOVE 1 TO RK.
           DELETE RELA INVALID KEY DISPLAY "BAD DEL".
           DISPLAY "DELETE " FS.
           MOVE 1 TO RK.
           READ RELA INVALID KEY DISPLAY "GONE " FS.
           MOVE 2 TO RK.
           READ RELA INVALID KEY DISPLAY "BAD R2".
           DISPLAY "KEPT " RA.
           OPEN OUTPUT RELB.
           MOVE 7 TO RKB. MOVE "SHARED-B" TO RB.
           DISPLAY "SAME RA " RA.
           CLOSE RELB.
           CLOSE RELA WITH LOCK.
           DISPLAY "CLOSE-LOCK " FS.
           OPEN INPUT RELA.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_2_6_3-1
      *> rules: [1985-GR-VIII.2.6.3-1]
      *> accept: [85]
      *>---
      *> Each WRITE carries INVALID KEY: the file has no USE AFTER
      *> STANDARD EXCEPTION procedure, so §1985:VIII.4.9.3 SR3
      *> requires the phrase (kb/Work PB5076).
      *> §1985:VIII.2.6.3 GR1 (THE I-O-CONTROL PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RERUNREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELFILE ASSIGN TO "RELDATA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-KEY.
       I-O-CONTROL.
           RERUN ON SYSRR EVERY 100 RECORDS OF RELFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  RELFILE.
       01  REL-REC         PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY          PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RELFILE.
           MOVE "REC 1 OK" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "INVALID KEY".
           CLOSE RELFILE.
           OPEN INPUT RELFILE.
           READ RELFILE
               AT END DISPLAY "NO RECORD".
           DISPLAY REL-REC.
           CLOSE RELFILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM RERUNREL.
      *>--- test
      *> id: g85_bf07_07
      *> rules: [1985-GR-VIII.2.6.3-2]
      *> accept: [85]
      *>---
      *> §1985:VIII.2.6.3 GR2 - "The SAME clause for the Relative I-O
      *> module is the same as the SAME clause for the Sequential I-O
      *> module. Thus the specifications for the SAME clause are
      *> located on page VII-19." So the Sequential I-O SAME clause
      *> holds for RELATIVE files:
      *> §1985:VII.2.13.3 SR3 - more than one SAME clause, with c's
      *>   additional file-name: SAME AREA R1 R2; SAME RECORD AREA
      *>   R1 R2 R3 (all relative). Accepted.
      *> §1985:VII.2.13.4 GR2 - a record in the SAME RECORD AREA is a
      *>   record of each file open in the output mode and of the most
      *>   recently read input file; records align on the leftmost
      *>   character position.
      *> W1 - R1 and R3 open OUTPUT; MOVE "ABCDEFGH" to R1-REC: R3's
      *>   record (fields of 3 + 5) reads ABC/DEFGH.
      *> W2 - WRITE R3-REC (relative record 1) with no MOVE to it; read
      *>   back from R3 by key: ABCDEFGH.
      *> R1 - R3 open INPUT, R1 open OUTPUT; R1-REC set to all Z; READ
      *>   R3 key 1: R1-REC shows ABCDEFGH (an unshared area keeps Z).
      *> The Sequential I-O rules quoted are the content GR2 imports;
      *> only GR2 is this case's row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0707.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R1 ASSIGN TO "BF0707R1"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK1.
           SELECT R2 ASSIGN TO "BF0707R2"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK2.
           SELECT R3 ASSIGN TO "BF0707R3"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK3
               FILE STATUS IS ST3.
       I-O-CONTROL.
           SAME AREA FOR R1 R2
           SAME RECORD AREA FOR R1 R2 R3.
       DATA DIVISION.
       FILE SECTION.
       FD  R1.
       01  R1-REC PIC X(8).
       FD  R2.
       01  R2-REC PIC X(8).
       FD  R3.
       01  R3-REC.
           05  R3-A PIC X(3).
           05  R3-B PIC X(5).
       WORKING-STORAGE SECTION.
       01  RK1 PIC 9.
       01  RK2 PIC 9.
       01  RK3 PIC 9.
       01  ST3 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT R1 R3.
           MOVE "ABCDEFGH" TO R1-REC.
           DISPLAY "W1 [" R3-A "][" R3-B "]".
           MOVE 1 TO RK3.
           WRITE R3-REC INVALID KEY DISPLAY "W1 INVALID".
           CLOSE R1 R3.
           OPEN INPUT R3.
           MOVE 1 TO RK3.
           READ R3 INVALID KEY DISPLAY "W2 INVALID".
           DISPLAY "W2 [" R3-REC "] " ST3.
           CLOSE R3.
           OPEN INPUT R3.
           OPEN OUTPUT R1.
           MOVE ALL "Z" TO R1-REC.
           MOVE 1 TO RK3.
           READ R3 INVALID KEY DISPLAY "R1 INVALID".
           DISPLAY "R1 [" R1-REC "]".
           CLOSE R1 R3.
           EXIT PROGRAM.
       END PROGRAM G85BF0707.
