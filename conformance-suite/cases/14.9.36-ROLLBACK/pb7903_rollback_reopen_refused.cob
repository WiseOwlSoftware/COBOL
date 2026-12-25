*>--- conformance-case
*> id: pb7903_rollback_reopen_refused
*> rules: [GR-14.9.36.4-3, GR-9.1.15-p8, GR-9.1.13.1-p5, GR-12.4.5.3-3]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.7]
*> portable: unverified
*> source-format: free
*>---
*> NOT PORTABLE: the text does not say what a ROLLBACK does with a file that cannot be
*> opened again; the expected lines are the choice of WiseOwl COBOL
*> (docs/conformance/5/A.4.3.md).
*> kb/Work PB7903 - a file that cannot be opened again by a ROLLBACK (docs/conformance/5/A.4.3.md). A and C are open INPUT at the
*> COMMIT and closed after it. A's ASSIGN USING then associates it with a second physical file, and its OPEN there gives up what
*> was kept of the first (ISO 12.4.5.3 GR3); B, which no clause names, opens the first with SHARING WITH NO OTHER, 00.
*> ISO 14.9.36.4 GR3 restores A "to the state they were in at the execution of the last COMMIT statement": open INPUT on the
*> first file, which B's file lock refuses, 61 (ISO 9.1.13.9 item 1). The implementor's determination: A stays closed, its I-O
*> status is that OPEN's and is in its FILE STATUS item, its exception condition (EC-I-O-FILE-SHARING, nonfatal, 9.1.13.1) goes to
*> the ROLLBACK statement's exception processing, and every other file is restored: C is open again.
*> Then B is closed and a second ROLLBACK restores A: the record of the first file, and FILE STATUS as at the COMMIT.
      >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7903R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN USING A-NAME
               SHARING WITH ALL OTHER FILE STATUS IS SA.
           SELECT B ASSIGN TO "pb7903r1.dat"
               SHARING WITH NO OTHER FILE STATUS IS SB.
           SELECT C ASSIGN TO "pb7903r3.dat"
               SHARING WITH ALL OTHER FILE STATUS IS SC.
       I-O-CONTROL.
           APPLY COMMIT ON A C.
       DATA DIVISION.
       FILE SECTION.
       FD A.
       01 AREC PIC X(4).
       FD B.
       01 BREC PIC X(4).
       FD C.
       01 CREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 A-NAME PIC X(12).
       01 SA PIC XX.
       01 SB PIC XX.
       01 SC PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       H-P.
           DISPLAY "DECLARATIVE " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
               " SA=" SA " SC=" SC.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "pb7903r2.dat" TO A-NAME
           OPEN OUTPUT A
           MOVE "A002" TO AREC
           WRITE AREC
           CLOSE A
           MOVE "pb7903r1.dat" TO A-NAME
           OPEN OUTPUT A
           MOVE "A001" TO AREC
           WRITE AREC
           CLOSE A
           OPEN OUTPUT C
           MOVE "C001" TO CREC
           WRITE CREC
           CLOSE C
           OPEN INPUT A
           OPEN INPUT C
           COMMIT
           CLOSE A
           CLOSE C
           MOVE "pb7903r2.dat" TO A-NAME
           OPEN INPUT A
           DISPLAY "A OPEN SECOND FILE " SA
           OPEN INPUT B
           DISPLAY "B OPEN FIRST FILE " SB
           ROLLBACK
           DISPLAY "AFTER ROLLBACK SA=" SA
           READ C
           DISPLAY "C READ " CREC " " SC
           READ B
           DISPLAY "B READ " BREC " " SB
           CLOSE B
           ROLLBACK
           DISPLAY "AFTER SECOND ROLLBACK SA=" SA
           READ A
           DISPLAY "A READ " AREC " " SA
           CLOSE A
           CLOSE C
           STOP RUN.
