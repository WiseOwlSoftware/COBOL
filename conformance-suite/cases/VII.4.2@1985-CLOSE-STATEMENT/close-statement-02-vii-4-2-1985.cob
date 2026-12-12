      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_4_2_4-3
      *> rules: [1985-GR-VII.4.2.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.2.4 GR3 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSET.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISKF1
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS F1-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(7).
       WORKING-STORAGE SECTION.
       01  F1-ST PIC XX.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       F1-ERR-P.
           DISPLAY "USE " F1-ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "REC-ONE" TO R1.
           WRITE R1.
           CLOSE F1 UNIT.
           MOVE "REC-TWO" TO R1.
           WRITE R1.
           CLOSE F1 REEL FOR REMOVAL.
           MOVE "REC-TRE" TO R1.
           WRITE R1.
           CLOSE F1 WITH NO REWIND.
           OPEN INPUT F1.
           PERFORM READ-PARA UNTIL EOF-SW = "Y".
           CLOSE F1 WITH LOCK.
           DISPLAY "LOCK " F1-ST.
           OPEN INPUT F1.
           EXIT PROGRAM.
       READ-PARA.
           READ F1 AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N" DISPLAY R1.
       END PROGRAM CLOSET.
      *>--- test
      *> id: 1985-GR-VII_4_2_4-3-use-85
      *> rules: [1985-GR-VII.4.2.4-3]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.2.4 GR3: "The file is locked and cannot be
      *> opened again during this execution of this run unit"
      *> CLOSE UNIT, CLOSE REEL FOR REMOVAL and CLOSE WITH NO REWIND
      *> per the table; CLOSE WITH LOCK locks the file so that the
      *> OPEN that follows ends 38.
      *> Sibling of the withdrawn 1985-GR-VII_4_2_4-3 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSETU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISKF1
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS F1-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(7).
       WORKING-STORAGE SECTION.
       01  F1-ST PIC XX.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       F1-ERR-P.
           DISPLAY "USE " F1-ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "REC-ONE" TO R1.
           WRITE R1.
           CLOSE F1 UNIT.
           MOVE "REC-TWO" TO R1.
           WRITE R1.
           CLOSE F1 REEL FOR REMOVAL.
           MOVE "REC-TRE" TO R1.
           WRITE R1.
           CLOSE F1 WITH NO REWIND.
           OPEN INPUT F1.
           PERFORM READ-PARA UNTIL EOF-SW = "Y".
           CLOSE F1 WITH LOCK.
           DISPLAY "LOCK " F1-ST.
           OPEN INPUT F1.
           STOP RUN.
       READ-PARA.
           READ F1 AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N" DISPLAY R1.
      *>--- test
      *> id: pb141_close_forms-use-85
      *> rules: [1985-GR-VII.4.2.4-3]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "the referenced file is on a non-reel/unit
      *> medium"
      *> The CLOSE formats REEL, UNIT FOR REMOVAL and WITH NO REWIND
      *> are successful on every category of file (§1985:VII.4.2.4
      *> GR2, GR3 table 1); the NO REWIND form closes the file, which
      *> is then opened and read again (a removed reel/unit "may be
      *> accessed again ... if a CLOSE statement without the REEL or
      *> UNIT phrase is subsequently executed", GR3 D). Each shows only
      *> its status class, 0: the status is 07 on a non-reel/unit
      *> medium and 00 on a reel/unit one, and which medium the ASSIGN
      *> literal names is the implementor's (§1985:VII.2.3.4 GR3).
      *> kb/Work PB6897: the test claims row GR3 (table 1), whose outcomes it shows, and not row GR2: GR2 only defines the
      *> three file categories, and the one output that told a category apart, the 07, is now hidden behind the status
      *> class. Every outcome left holds for every category, so no portable program shows which category a file is in.
      *> Sibling of the withdrawn pb141_close_forms
      *> (kb/Work PB6880, PB6883, PB6888), with no critical I-O
      *> status: every I-O statement it runs is successful or an
      *> at end condition, so nothing is left to the implementor
      *> action after a critical status (§1985:VII.1.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB141CFU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb141cf.dat"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT S
           MOVE "DATA0001" TO S-REC
           WRITE S-REC
           CLOSE S REEL
           DISPLAY "REEL=" WS-ST (1:1)
           CLOSE S UNIT FOR REMOVAL
           DISPLAY "UNITR=" WS-ST (1:1)
           CLOSE S WITH NO REWIND
           DISPLAY "NOREW=" WS-ST (1:1)
           OPEN INPUT S
           DISPLAY "REOPEN=" WS-ST
           READ S AT END CONTINUE END-READ
           DISPLAY "READ=" WS-ST " REC=" S-REC
           CLOSE S
           EXIT PROGRAM.
       END PROGRAM PB141CFU.
      *>--- test
      *> id: pb5210_close_lock_exception_paths-use-85
      *> rules: [1985-GR-VII.4.2.4-3]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.2.4 GR3: "The file is locked and cannot be
      *> opened again during this execution of this run unit"
      *> A file closed without LOCK is opened again (00); closed WITH
      *> LOCK it cannot be opened again in the run unit: the OPEN
      *> ends 38 in the USE procedure.
      *> Sibling of the withdrawn
      *> pb5210_close_lock_exception_paths_85 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5210XU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT N1 ASSIGN TO "pb5210ux.dat" FILE STATUS IS ST.
           SELECT N2 ASSIGN TO "pb5210ux.dat" FILE STATUS IS ST.
           SELECT S1 ASSIGN TO "pb5210ux.dat" FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  N1.
       01  N1-REC PIC X(4).
       FD  N2.
       01  N2-REC PIC X(4).
       FD  S1.
       01  S1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S1.
       D1-P.
           DISPLAY "USE S1 " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT N2.
           DISPLAY "OPEN OUTPUT N2 " ST.
           MOVE "AAAA" TO N2-REC.
           WRITE N2-REC.
           DISPLAY "WRITE N2 " ST.
           CLOSE N2.
           DISPLAY "CLOSE N2 " ST.
           OPEN INPUT N1.
           DISPLAY "OPEN INPUT N1 " ST.
           READ N1 AT END DISPLAY "N1 AT END".
           DISPLAY "READ N1 " ST " " N1-REC.
           CLOSE N1.
           DISPLAY "CLOSE N1 " ST.
           OPEN INPUT S1.
           DISPLAY "OPEN INPUT S1 " ST.
           CLOSE S1 WITH LOCK.
           DISPLAY "CLOSE S1 WITH LOCK " ST.
           OPEN INPUT S1.
           DISPLAY "UNREACHED".
           STOP RUN.
      *>--- test
      *> id: pb5210_close_lock_exception_paths_85
      *> rules: [1985-GR-VII.4.2.4-3, 1985-GR-VII.1.3.5-L2.3, 1985-GR-VII.1.3.5-L2.4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5210 -- the abnormal paths of the COBOL-85 physical-
      *> file lock. §1985:VII.4.2.4 GR1: "A CLOSE statement may only be
      *> executed for a file in an open mode", and a CLOSE of a file not
      *> in the open mode is I-O status 42 (§1985:VII.1.3.5 item b, "A
      *> CLOSE statement is attempted for a file not in the open mode").
      *> PART 1: a CLOSE WITH LOCK of a never-opened file-name N1 is 42,
      *> closes nothing and locks nothing, so the physical file opens
      *> through the second file-name N2 (OUTPUT, 00) and through N1
      *> itself (INPUT, 00) and the record N2 wrote reads back.
      *> PART 2: S1 and S2 name the same physical file (§1985:II.2,
      *> "mean the physical file regardless of the file-name used in the
      *> COBOL program"). S1 opens INPUT; S2's OPEN of the file S1 holds
      *> open is 41 (§1985:VII.1.3.5, "An OPEN statement is attempted for
      *> a file in the open mode"; kb/Work PB6161), so S2 never opens
      *> and its CLOSE is 42. CLOSE S1 WITH LOCK locks the physical
      *> file, and §1985:VII.4.2.4 GR3's lock is that the file "cannot be
      *> opened again during this execution of this run unit": the next
      *> OPEN through S2, and through S1, is 38 (§1985:VII.1.3.5 item e,
      *> "an OPEN statement is attempted on a file previously closed
      *> with lock").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5210X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT N1 ASSIGN TO "pb5210x.dat" FILE STATUS IS ST.
           SELECT N2 ASSIGN TO "pb5210x.dat" FILE STATUS IS ST.
           SELECT S1 ASSIGN TO "pb5210x.dat" FILE STATUS IS ST.
           SELECT S2 ASSIGN TO "pb5210x.dat" FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  N1.
       01  N1-REC PIC X(4).
       FD  N2.
       01  N2-REC PIC X(4).
       FD  S1.
       01  S1-REC PIC X(4).
       FD  S2.
       01  S2-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CLOSE N1 WITH LOCK.
           DISPLAY "CLOSE N1 WITH LOCK (NOT OPEN) " ST.
           OPEN OUTPUT N2.
           DISPLAY "OPEN OUTPUT N2 " ST.
           MOVE "AAAA" TO N2-REC.
           WRITE N2-REC.
           DISPLAY "WRITE N2 " ST.
           CLOSE N2.
           DISPLAY "CLOSE N2 " ST.
           OPEN INPUT N1.
           DISPLAY "OPEN INPUT N1 " ST.
           READ N1 AT END DISPLAY "N1 AT END".
           DISPLAY "READ N1 " ST " " N1-REC.
           CLOSE N1.
           DISPLAY "CLOSE N1 " ST.
           OPEN INPUT S1.
           DISPLAY "OPEN INPUT S1 " ST.
           OPEN INPUT S2.
           DISPLAY "OPEN INPUT S2 " ST.
           CLOSE S1 WITH LOCK.
           DISPLAY "CLOSE S1 WITH LOCK " ST.
           CLOSE S2.
           DISPLAY "CLOSE S2 " ST.
           OPEN INPUT S2.
           DISPLAY "OPEN INPUT S2 " ST.
           OPEN INPUT S1.
           DISPLAY "OPEN INPUT S1 " ST.
           EXIT PROGRAM.
       END PROGRAM PB5210X.
      *>--- test
      *> id: pb5847_cancel_implicit_close_status-use-85
      *> rules: [1985-GR-VII.4.2.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:X.5.3.4 GR10: "an implicit CLOSE statement without any
      *> optional phrases is executed for each file in the open mode"
      *> §1985:VII.4.2.4 GR4: "The execution of the CLOSE statement
      *> causes the value of the I-O status associated with
      *> file-name-1 to be updated"
      *> The CANCEL of a program with a file left open closes it as a
      *> CLOSE would and updates its I-O status (00), also when the
      *> file belongs to a program contained in the cancelled one.
      *> Sibling of the withdrawn pb5847_cancel_implicit_close_status_85
      *> (kb/Work PB6880, PB6883, PB6888), with no critical I-O
      *> status: every I-O statement it runs is successful or an
      *> at end condition, so nothing is left to the implementor
      *> action after a critical status (§1985:VII.1.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V5847M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GST PIC XX GLOBAL.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "V5847S".
           DISPLAY "A " GST.
           CANCEL "V5847S".
           DISPLAY "B " GST.
           CALL "V5847S".
           CANCEL "V5847S".
           CALL "V5847C".
           DISPLAY "F " GST.
           CANCEL "V5847C".
           DISPLAY "G " GST.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V5847S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "V5847A.DAT"
               FILE STATUS IS GST.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WR PIC X(4).
       PROCEDURE DIVISION.
       P-SUB.
           OPEN OUTPUT WF.
           DISPLAY "C " GST.
           MOVE "AAAA" TO WR. WRITE WR. CLOSE WF.
           OPEN INPUT WF.
           READ WF AT END DISPLAY "UNEXPECTED EOF".
           READ WF AT END CONTINUE.
           EXIT PROGRAM.
       END PROGRAM V5847S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V5847C.
       PROCEDURE DIVISION.
       P-CONT.
           CALL "V5847I".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V5847I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "V5847C.DAT"
               FILE STATUS IS GST.
       DATA DIVISION.
       FILE SECTION.
       FD  IF1.
       01  IR PIC X(4).
       PROCEDURE DIVISION.
       P-INNER.
           OPEN OUTPUT IF1. MOVE "CCCC" TO IR. WRITE IR. CLOSE IF1.
           OPEN INPUT IF1.
           READ IF1 AT END DISPLAY "UNEXPECTED EOF".
           READ IF1 AT END CONTINUE.
           EXIT PROGRAM.
       END PROGRAM V5847I.
       END PROGRAM V5847C.
       END PROGRAM V5847M.
      *>--- test
      *> id: pb5847_initial_exit_implicit_close_status-use-85
      *> rules: [1985-GR-VII.4.2.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:X.5.4.4 GR3: "is equivalent also to executing a CANCEL
      *> statement referencing that program"
      *> §1985:VII.4.2.4 GR4: "The execution of the CLOSE statement
      *> causes the value of the I-O status associated with
      *> file-name-1 to be updated"
      *> The EXIT PROGRAM of an INITIAL program closes the files it
      *> left open as a CLOSE would and updates their I-O status
      *> (00).
      *> Sibling of the withdrawn pb5847_initial_exit_implicit_close_status_85
      *> (kb/Work PB6880, PB6883, PB6888), with no critical I-O
      *> status: every I-O statement it runs is successful or an
      *> at end condition, so nothing is left to the implementor
      *> action after a critical status (§1985:VII.1.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. U5847X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GST PIC XX GLOBAL.
       01  OP  PIC X GLOBAL.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE "R" TO OP.
           CALL "U5847Y".
           DISPLAY "A " GST.
           CALL "U5847Y".
           DISPLAY "A " GST.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. U5847Y IS INITIAL PROGRAM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT YF ASSIGN TO "U5847Y.DAT"
               FILE STATUS IS GST.
       DATA DIVISION.
       FILE SECTION.
       FD  YF.
       01  YR PIC X(4).
       PROCEDURE DIVISION.
       P-INIT.
           OPEN OUTPUT YF.
           IF OP = "N"
               CLOSE YF
               CLOSE YF
               GO TO P-EXIT.
           DISPLAY "O " GST.
           MOVE "YYYY" TO YR. WRITE YR. CLOSE YF.
           OPEN INPUT YF.
           READ YF AT END DISPLAY "UNEXPECTED EOF".
           READ YF AT END DISPLAY "S " GST.
       P-EXIT.
           EXIT PROGRAM.
       END PROGRAM U5847Y.
       END PROGRAM U5847X.
      *>--- test
      *> id: 1985-GR-VII_4_2_4-6
      *> rules: [1985-GR-VII.4.2.4-6]
      *> accept: [85]
      *>---
      *> §1985:VII.4.2.4 GR6 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSEREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO DISKFILE
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-SAVE PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "ABCDE" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
           READ F INTO W-SAVE AT END MOVE "EOF  " TO W-SAVE.
           CLOSE F.
           DISPLAY W-SAVE.
           EXIT PROGRAM.
       END PROGRAM CLOSEREC.
      *>--- test
      *> id: g85_bf18_02-first-use-85
      *> rules: [1985-GR-VII.4.2.4-8]
      *> accept: [85]
      *> main: yes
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
       PROGRAM-ID. G85BF1802F.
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
           STOP RUN.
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
           CLOSE FA S1.
           DISPLAY "UNREACHED".
           STOP RUN.
      *>--- test
      *> id: g85_bf18_02-last-use-85
      *> rules: [1985-GR-VII.4.2.4-8]
      *> accept: [85]
      *> main: yes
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
           STOP RUN.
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
           STOP RUN.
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
      *>--- test
      *> id: g85_bf18_02
      *> rules: [1985-SR-VII.4.2.3-1, 1985-GR-VII.4.2.4-8]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.2.3 SR1 - "The files referenced in the CLOSE
      *> statement need not all have the same organization or access."
      *> Each CLOSE below names two sequential files and a relative file
      *> in the random access mode; the program must translate at 85.
      *> §1985:VII.4.2.4 GR8 - a CLOSE naming several files is the same
      *> as a separate CLOSE for each, in the order written. A separate
      *> CLOSE updates that file's own I-O status (§1985:VII.4.2.4 GR4)
      *> and removes that file from the open mode (§1985:VII.4.2.4 GR7).
      *> So each status, set to 99 before the statement, reads 00 after
      *> it (§1985:VII.1.3.5 GRL2.1 item a), and each file can be OPENed
      *> again with 00, never the "OPEN statement is attempted for a
      *> file in the open mode" status 41 (§1985:VII.1.3.5 GRL2.4 item
      *> a). The records read back show each file was closed whole. Each
      *> leg fails if any one named file is skipped: its status stays
      *> 99, or its re-OPEN reports 41, or its record is lost.
      *> The order clause of §1985:VII.4.2.4 GR8: FA is never opened, so
      *> its CLOSE gets status 42, "A CLOSE statement is attempted for a
      *> file not in the open mode" (§1985:VII.1.3.5 GRL2.4 item b). 42
      *> is unsuccessful, so FA's USE AFTER STANDARD EXCEPTION procedure
      *> runs (§1985:VII.4.6.4 GR5) and shows the other files' status at
      *> that moment. "CLOSE FA S1" must close FA first: S1's status is
      *> still 99 in the procedure. "CLOSE S2 FA" must close S2 first:
      *> its status is already 00. A 4x status is critical, and the
      *> implementor chooses the action only after the USE procedure has
      *> run (§1985:VII.1.3.5), so the procedure's line is fixed by the
      *> 1985 text. Reaching the second leg relies on WiseOwl COBOL's
      *> choice to continue with the next statement
      *> (docs/conformance/3.5), and the second leg closes a different
      *> file so that nothing in it depends on how the first CLOSE
      *> ended.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1802.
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
           CLOSE FA S1.
           MOVE "99" TO STA ST1 ST2.
           CLOSE S2 FA.
           EXIT PROGRAM.
       END PROGRAM G85BF1802.
