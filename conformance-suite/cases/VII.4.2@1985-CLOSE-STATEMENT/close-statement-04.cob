      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf18_02-last-use-85
      *> rules: [1985-GR-VII.4.2.4-8]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.2.4 GR8: "the result of executing this CLOSE
      *> statement is the same as if a separate CLOSE statement had
      *> been written for each file-name-1 in the same order as
      *> specified"
      *> A CLOSE naming several files acts as one CLOSE per file in
      *> the order written: the file that is not open (FA) ends 42 in
      *> its USE procedure, and the files named before it are already
      *> closed (status 00), those after it untouched (99).
      *> Sibling of the withdrawn g85_bf18_02 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1802L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "G85BF1802A.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT S2 ASSIGN TO "G85BF1802B.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST2.
           SELECT RL ASSIGN TO "G85BF1802C.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS ST3.
           SELECT FA ASSIGN TO "G85BF1802F.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS STA.
       DATA DIVISION.
       FILE SECTION.
       FD  S1.
       01  S1-REC PIC X(4).
       FD  S2.
       01  S2-REC PIC X(4).
       FD  RL.
       01  RL-REC PIC X(4).
       FD  FA.
       01  FA-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       01  STA PIC XX.
       01  RK PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       FA-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FA.
       FA-PARA.
           DISPLAY "USE-A " STA
               " S1=" ST1
               " S2=" ST2.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT S1 S2 RL.
           MOVE "AAAA" TO S1-REC.
           WRITE S1-REC.
           MOVE "BBBB" TO S2-REC.
           WRITE S2-REC.
           MOVE 1 TO RK.
           MOVE "CCCC" TO RL-REC.
           WRITE RL-REC INVALID KEY DISPLAY "WRITE INVALID".
           MOVE "99" TO ST1 ST2 ST3.
           CLOSE S1 RL S2.
           DISPLAY "CLOSE-1 " ST1 " " ST3 " " ST2.
           OPEN INPUT S1 RL S2.
           DISPLAY "REOPEN " ST1 " " ST3 " " ST2.
           READ S1 AT END DISPLAY "S1 EOF".
           DISPLAY "S1 " S1-REC.
           READ S2 AT END DISPLAY "S2 EOF".
           DISPLAY "S2 " S2-REC.
           MOVE 1 TO RK.
           READ RL INVALID KEY DISPLAY "RL INVALID".
           DISPLAY "RL " RL-REC.
           MOVE "99" TO ST1 ST2 ST3.
           CLOSE RL S2 S1.
           DISPLAY "CLOSE-2 " ST3 " " ST2 " " ST1.
           OPEN INPUT S2 RL S1.
           DISPLAY "REOPEN-2 " ST2 " " ST3 " " ST1.
           CLOSE S2 RL S1.
           DISPLAY "CLOSE-3 " ST2 " " ST3 " " ST1.
           OPEN INPUT S1.
           OPEN INPUT S2.
           MOVE "99" TO STA ST1 ST2.
           CLOSE S2 FA.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM G85BF1802L.
      *>--- test
      *> id: 1985-SR-VII_4_2_3-1
      *> rules: [1985-SR-VII.4.2.3-1]
      *> accept: [85]
      *>---
      *> §1985:VII.4.2.3 SR1 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSMIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO SEQFILE
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       77  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE REL-FILE.
           MOVE "SEQREC0001" TO SEQ-REC.
           WRITE SEQ-REC.
           MOVE 1 TO REL-KEY.
           MOVE "RELREC0001" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "BAD KEY".
           CLOSE SEQ-FILE REL-FILE.
           OPEN INPUT SEQ-FILE REL-FILE.
           READ SEQ-FILE AT END DISPLAY "SEQ EOF".
           DISPLAY SEQ-REC.
           READ REL-FILE NEXT RECORD AT END DISPLAY "REL EOF".
           DISPLAY REL-REC.
           CLOSE REL-FILE SEQ-FILE.
           DISPLAY "CLOSED BOTH".
           EXIT PROGRAM.
       END PROGRAM CLOSMIX.
