      *>--- conformance-case
      *> id: pb7032_indexed_io_control_forms_85
      *> rules: [1985-FMT-IX.2.8.2, 1985-GR-IX.2.8.3-1, 1985-GR-IX.2.8.3-2]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7142: NOT PORTABLE. It writes the forms of the RERUN
      *>   clause, of which "The implementor must provide at least one"
      *>   (§1985:C.2 item 15), with RERUN ON implementor-names and an
      *>   EVERY condition-name of the switch SWITCH-1, an
      *>   implementor-name (§1985:C.2 item 12).
      *> §1985:IX.2.8.2 and §1985:IX.2.8.3 GR1, GR2: the I-O-CONTROL
      *> paragraph of a program with indexed files holds the RERUN
      *> clause of the Sequential I-O module (§1985:VII.2.12.2) in each
      *> of its forms and the SAME clause (§1985:VII.2.13.2). The
      *> clauses are written one after another: RERUN with EVERY, with
      *> OF, with CLOCK-UNITS, with a condition-name of a switch of
      *> SPECIAL-NAMES, and again with EVERY and OF left out, then SAME
      *> AREA without RECORD. The RERUN clause fixes only where
      *> rerun information is recorded (§1985:VII.2.12.4 GR1), which
      *> the program does not see, so the program runs as if the clauses
      *> were absent: each indexed file, one at a time as SAME AREA
      *> requires (§1985:VII.2.13.4 GR1), takes a record and gives it
      *> back. Each leg fails if a clause is refused or disturbs the
      *> run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032I07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS RERUN-SWITCH
               ON STATUS IS RERUN-ON
               OFF STATUS IS RERUN-OFF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-A ASSIGN TO "PB7032I7A"
               ORGANIZATION IS INDEXED
               RECORD KEY IS A-KEY.
           SELECT IX-B ASSIGN TO "PB7032I7B"
               ORGANIZATION IS INDEXED
               RECORD KEY IS B-KEY.
       I-O-CONTROL.
           SAME AREA FOR IX-A IX-B
           RERUN ON SYSRR1 EVERY 100 RECORDS OF IX-A
           RERUN ON SYSRR2 EVERY 50 CLOCK-UNITS
           RERUN ON SYSRR3 EVERY RERUN-ON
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
