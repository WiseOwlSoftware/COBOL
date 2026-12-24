      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-12
      *> rules: [2002-GR-14.8.29.3-12, 2014-GR-14.9.29.3-10,
      *>    2014-GR-14.9.29.3-13]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-24, 2002-B.3-28, 2014-A.3-26, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR12 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDCTL.
      *> §2002:14.8.29.3 GR12. b)1: a record operation conflict ('51')
      *> on a connector with a USE procedure runs the declarative, then
      *> control goes to the end of the READ (NOT INVALID KEY skipped).
      *> b)2: the same conflict with no USE procedure goes to the end of
      *> the READ. c): a successful READ runs NOT INVALID KEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA ASSIGN TO "rdctl.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KA FILE STATUS IS SA
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
           SELECT RB ASSIGN TO "rdctl.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KB FILE STATUS IS SB
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
           SELECT RC ASSIGN TO "rdctl.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KC FILE STATUS IS SC
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RA.
       01  RA-REC PIC X(4).
       FD  RB.
       01  RB-REC PIC X(4).
       FD  RC.
       01  RC-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  KA PIC 9(4).
       01  KB PIC 9(4).
       01  KC PIC 9(4).
       01  SA PIC XX.
       01  SB PIC XX.
       01  SC PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-B SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RB.
       D-B-P.
           DISPLAY "USE-B " SB.
       END DECLARATIVES.
       M SECTION.
       MAIN.
           OPEN OUTPUT RA
           MOVE 1 TO KA
           MOVE "REC1" TO RA-REC
           WRITE RA-REC
           CLOSE RA
           OPEN I-O RA
           OPEN I-O RB
           OPEN I-O RC
           MOVE 1 TO KA
           READ RA WITH LOCK
               INVALID KEY DISPLAY "IK-A-WRONG"
               NOT INVALID KEY DISPLAY "NIK-A " SA " " RA-REC
           END-READ
           MOVE 1 TO KB
           READ RB
               INVALID KEY DISPLAY "IK-B-WRONG"
               NOT INVALID KEY DISPLAY "NIK-B-WRONG"
           END-READ
           DISPLAY "AFTER-B " SB
           MOVE 1 TO KC
           READ RC
               INVALID KEY DISPLAY "IK-C-WRONG"
               NOT INVALID KEY DISPLAY "NIK-C-WRONG"
           END-READ
           DISPLAY "AFTER-C " SC
           CLOSE RA
           CLOSE RB
           CLOSE RC
           STOP RUN.
