      *>--- conformance-case
      *> id: pb7032_relative_io_control_forms_85
      *> rules: [1985-FMT-VIII.2.6.2, 1985-GR-VIII.2.6.3-1, 1985-GR-VIII.2.6.3-2]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7142: NOT PORTABLE. It writes the forms of the RERUN
      *>   clause, of which "The implementor must provide at least one"
      *>   (§1985:C.2 item 15), with RERUN ON implementor-names and an
      *>   EVERY condition-name of the switch SWITCH-1, an
      *>   implementor-name (§1985:C.2 item 12).
      *> §1985:VIII.2.6.2 and §1985:VIII.2.6.3 GR1, GR2: the I-O-CONTROL
      *> paragraph of a program with relative files holds the RERUN
      *> clause of the Sequential I-O module (§1985:VII.2.12.2) in each
      *> of its forms and the SAME clause (§1985:VII.2.13.2). The
      *> clauses are written one after another: RERUN with EVERY, with
      *> OF, with CLOCK-UNITS, with a condition-name of a switch of
      *> SPECIAL-NAMES, and again with EVERY and OF left out, then SAME
      *> AREA without RECORD. The RERUN clause fixes only where
      *> rerun information is recorded (§1985:VII.2.12.4 GR1), which
      *> the program does not see, so the program runs as if the clauses
      *> were absent: each relative file, one at a time as SAME AREA
      *> requires (§1985:VII.2.13.4 GR1), takes a record and gives it
      *> back. Each leg fails if a clause is refused or disturbs the
      *> run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032R05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS RERUN-SWITCH
               ON STATUS IS RERUN-ON
               OFF STATUS IS RERUN-OFF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-A ASSIGN TO "PB7032R5A"
               ORGANIZATION IS RELATIVE.
           SELECT REL-B ASSIGN TO "PB7032R5B"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           SAME AREA FOR REL-A REL-B
           RERUN ON SYSRR1 EVERY 100 RECORDS OF REL-A
           RERUN ON SYSRR2 EVERY 50 CLOCK-UNITS
           RERUN ON SYSRR3 EVERY RERUN-ON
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
