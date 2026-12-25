      *>--- conformance-case
      *> id: 2002-GR-9_1_14-2-2
      *> rules: [2002-GR-9.1.14-2, 2002-GR-9.1.14-3,
      *>    2014-GR-9.1.14-2, 2014-GR-9.1.14-3, GR-9.1.15-2,
      *>    GR-9.1.15-3, 2014-GR-9.1.14-p1, 2002-GR-9.1.14-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:9.1.14 GR2: "The sharing with read only mode restricts
      *> concurrent access to a physical file through file connectors
      *> other than this one, to input mode. Associating this file
      *> connector with the physical file will be unsuccessful if the
      *> physical file is associated with another file connector whose
      *> open mode is other than input. If the OPEN statement is
      *> successful, subsequent requests to open the physical file
      *> through other file connectors in a mode other than input
      *> before this file connector is closed will be unsuccessful.
      *> Record locks are in effect." §2002:9.1.14 GR3: "The sharing
      *> with all other mode allows concurrent access to a physical
      *> file through other file connectors specifying input, I-O, or
      *> extend mode, subject to any further restrictions that apply.
      *> Record locks are in effect." With ALL OTHER, connector A locks
      *> record 1: the READ of B is refused it (status 51), reads it
      *> with IGNORING LOCK, and reads it after A is closed. With READ
      *> ONLY the lock is in effect between two input connectors in the
      *> same way. While A holds the file with READ ONLY, B is refused
      *> the I-O and the output mode (status 61) and gets the input
      *> mode. A compiler without locks or without the mode of the
      *> other connector prints another status.
      *> No READ asks for the other record while record 1 is locked:
      *> §2002:9.1.15 p6: "The implementor may specify circumstances
      *> other than a locked logical record that result in the return
      *> of a locked record status", such as the lock of a block that
      *> holds both.
      *> The later texts have the same rules: §2014:9.1.14 GR2,
      *> §2014:9.1.14 GR3, §2023:9.1.15 GR2, §2023:9.1.15 GR3.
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
      *> lock, and after A closes B reads it.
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
