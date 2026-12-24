      *>--- conformance-case
      *> id: 2002-GR-9_1_14-2-2
      *> rules: [2002-GR-9.1.14-2, 2014-GR-9.1.14-2, 2014-GR-9.1.14-3]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-24, 2002-B.3-28, 2014-A.3-26, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 GR2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "LCKDAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS.
           SELECT AF ASSIGN TO "LCKDAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS AK
               LOCK MODE IS MANUAL
               FILE STATUS IS SA.
           SELECT BF ASSIGN TO "LCKDAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS BK
               LOCK MODE IS MANUAL
               FILE STATUS IS SB.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WR PIC X(4).
       FD  AF.
       01  AR PIC X(4).
       FD  BF.
       01  BR PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS PIC XX.
       01  SA PIC XX.
       01  SB PIC XX.
       01  AK PIC 9(4).
       01  BK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WF
           MOVE "ONE " TO WR
           WRITE WR
           MOVE "TWO " TO WR
           WRITE WR
           CLOSE WF
      *> ALL OTHER: A locks record 1; B is refused it, B ignores the
      *> lock, B reads record 2 freely, and after A closes B reads 1.
           OPEN I-O SHARING WITH ALL OTHER AF
           OPEN I-O SHARING WITH ALL OTHER BF
           DISPLAY "AO OPEN " SA " " SB
           MOVE 1 TO AK
           READ AF WITH LOCK
           DISPLAY "AO A1 " SA " " AR
           MOVE 1 TO BK
           READ BF
           DISPLAY "AO B1 " SB
           MOVE 1 TO BK
           READ BF IGNORING LOCK
           DISPLAY "AO B1I " SB " " BR
           MOVE 2 TO BK
           READ BF
           DISPLAY "AO B2 " SB " " BR
           CLOSE AF
           MOVE 1 TO BK
           READ BF
           DISPLAY "AO B1C " SB " " BR
           CLOSE BF
      *> READ ONLY: both connectors input, same record lock.
           OPEN INPUT SHARING WITH READ ONLY AF
           OPEN INPUT SHARING WITH READ ONLY BF
           DISPLAY "RO OPEN " SA " " SB
           MOVE 1 TO AK
           READ AF WITH LOCK
           DISPLAY "RO A1 " SA " " AR
           MOVE 1 TO BK
           READ BF
           DISPLAY "RO B1 " SB
           MOVE 1 TO BK
           READ BF IGNORING LOCK
           DISPLAY "RO B1I " SB " " BR
           CLOSE AF
           CLOSE BF
      *> READ ONLY held by A (input): B's requests in a mode other than
      *> input, under any sharing phrase, are unsuccessful (61); B's
      *> INPUT request is a normal open (GR2, Table 20).
           OPEN INPUT SHARING WITH READ ONLY AF
           OPEN I-O SHARING WITH ALL OTHER BF
           DISPLAY "ROX I-O " SB
           OPEN OUTPUT SHARING WITH ALL OTHER BF
           DISPLAY "ROX OUTPUT " SB
           OPEN INPUT SHARING WITH ALL OTHER BF
           DISPLAY "ROX INPUT " SB
           CLOSE BF
           CLOSE AF
           STOP RUN.
