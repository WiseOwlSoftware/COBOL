      *>--- conformance-case
      *> id: pb7032_indexed_io_control_rerun_only_85
      *> rules: [1985-FMT-IX.2.8.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.8.2: the I-O-CONTROL
      *> paragraph of a program with indexed files holds RERUN clauses
      *> alone, with no SAME clause: the format makes every clause
      *> optional. The RERUN clause specifies when and where rerun
      *> information is recorded (§1985:VII.2.12.4 GR1), which the
      *> program does not see, so the program runs as it would
      *> without the paragraph:
      *> each indexed file in turn takes a record and gives it back.
      *> Each leg fails if the paragraph is refused or disturbs the
      *> run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032I13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-A ASSIGN TO "PB7032I13A"
               ORGANIZATION IS INDEXED
               RECORD KEY IS A-KEY.
           SELECT IX-B ASSIGN TO "PB7032I13B"
               ORGANIZATION IS INDEXED
               RECORD KEY IS B-KEY.
       I-O-CONTROL.
           RERUN ON SYSRR1 EVERY 100 RECORDS OF IX-A
           RERUN ON SYSRR4 5 RECORDS IX-B.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-A.
       01  A-REC.
           05  A-KEY        PIC X(2).
           05  A-DATA       PIC X(4).
       FD  IX-B.
       01  B-REC.
           05  B-KEY        PIC X(2).
           05  B-DATA       PIC X(4).
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-A.
           MOVE "A1AAAA" TO A-REC.
           WRITE A-REC INVALID KEY DISPLAY "A INVALID".
           CLOSE IX-A.
           OPEN INPUT IX-A.
           READ IX-A AT END DISPLAY "A EARLY END".
           DISPLAY "A " A-REC.
           CLOSE IX-A.
           OPEN OUTPUT IX-B.
           MOVE "B1BBBB" TO B-REC.
           WRITE B-REC INVALID KEY DISPLAY "B INVALID".
           CLOSE IX-B.
           OPEN INPUT IX-B.
           READ IX-B AT END DISPLAY "B EARLY END".
           DISPLAY "B " B-REC.
           CLOSE IX-B.
           STOP RUN.
