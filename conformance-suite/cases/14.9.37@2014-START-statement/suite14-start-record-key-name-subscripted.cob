      *>--- conformance-case
      *> id: suite14-start-record-key-name-subscripted
      *> rules: [2014-SR-14.9.37.2-4]
      *> flag: {kind: syntax, at: [2014]}
      *> control: suite14_start_key_names_control
      *> requires: [2014-A.3-34]
      *> source-format: fixed
      *>---
      *> §2014:14.9.37.2 SR4: "Data-name-1 or record-key-name-1 shall
      *> not be subscripted." The record-key-name XK is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W14A466B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL ASSIGN TO "w14st1.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT IX ASSIGN TO "w14st2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK SOURCE IS XB XA.
       DATA DIVISION.
       FILE SECTION.
       FD  RL.
       01  RL-R PIC X(3).
       FD  IX.
       01  IX-R.
           02  XA PIC X.
           02  XV PIC X(3).
           02  XB PIC X.
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RL IX
           MOVE 1 TO RK
           WRITE RL-R FROM "one"
               INVALID KEY DISPLAY "INVALID KEY"
           END-WRITE
           MOVE 2 TO RK
           WRITE RL-R FROM "two"
               INVALID KEY DISPLAY "INVALID KEY"
           END-WRITE
           WRITE IX-R FROM "Aaaa1"
               INVALID KEY DISPLAY "INVALID KEY"
           END-WRITE
           WRITE IX-R FROM "Bbbb2"
               INVALID KEY DISPLAY "INVALID KEY"
           END-WRITE
           CLOSE RL IX
           OPEN INPUT RL IX
           MOVE 2 TO RK
           START RL KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "INVALID KEY"
           END-START
           READ RL NEXT RECORD
               AT END DISPLAY "AT END"
           END-READ
           DISPLAY RL-R
           MOVE "B" TO XA
           MOVE "2" TO XB
<<         START IX KEY IS EQUAL TO XK (1)
               INVALID KEY DISPLAY "INVALID KEY"
           END-START
           READ IX NEXT RECORD
               AT END DISPLAY "AT END"
           END-READ
           DISPLAY IX-R
           CLOSE RL IX
           STOP RUN.
