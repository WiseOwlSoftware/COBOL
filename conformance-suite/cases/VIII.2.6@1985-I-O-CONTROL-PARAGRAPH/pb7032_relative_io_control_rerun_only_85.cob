      *>--- conformance-case
      *> id: pb7032_relative_io_control_rerun_only_85
      *> rules: [1985-FMT-VIII.2.6.2, 1985-SR-VII.2.12.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.6.2: the I-O-CONTROL
      *> paragraph of a program with relative files holds RERUN clauses
      *> alone, with no SAME clause: the format makes every clause
      *> optional. The RERUN clause specifies when and where rerun
      *> information is recorded (§1985:VII.2.12.4 GR1), which the
      *> program does not see, so the program runs as it would
      *> without the paragraph:
      *> each relative file in turn takes a record and gives it back.
      *> Each leg fails if the paragraph is refused or disturbs the
      *> run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032R13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-A ASSIGN TO "PB7032R13A"
               ORGANIZATION IS RELATIVE.
           SELECT REL-B ASSIGN TO "PB7032R13B"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           RERUN ON SYSRR1 EVERY 100 RECORDS OF REL-A
           RERUN ON SYSRR4 5 RECORDS REL-B.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-A.
       01  A-REC            PIC X(6).
       FD  REL-B.
       01  B-REC            PIC X(6).
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-A.
           MOVE "AAAAAA" TO A-REC.
           WRITE A-REC INVALID KEY DISPLAY "A INVALID".
           CLOSE REL-A.
           OPEN INPUT REL-A.
           READ REL-A AT END DISPLAY "A EARLY END".
           DISPLAY "A " A-REC.
           CLOSE REL-A.
           OPEN OUTPUT REL-B.
           MOVE "BBBBBB" TO B-REC.
           WRITE B-REC INVALID KEY DISPLAY "B INVALID".
           CLOSE REL-B.
           OPEN INPUT REL-B.
           READ REL-B AT END DISPLAY "B EARLY END".
           DISPLAY "B " B-REC.
           CLOSE REL-B.
           STOP RUN.
