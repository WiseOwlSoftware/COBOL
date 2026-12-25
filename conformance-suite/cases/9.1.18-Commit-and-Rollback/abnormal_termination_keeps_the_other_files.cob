      *>--- conformance-case
      *> id: abnormal_termination_keeps_the_other_files
      *> rules: [GR-9.1.18.5-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> output-file: {name: PLAIN.DAT, expected: abnormal_termination_keeps_the_other_files.dat}
      *>---
      *> §2023:9.1.18.5: "When a run unit terminates abnormally, all
      *> file changes made since the previous commit or, if none, the
      *> beginning of the run unit are rolled back for all files for
      *> which there are active APPLY COMMIT clauses."
      *> ROLL-FILE is subject to the APPLY COMMIT clause, PLAIN-FILE is
      *> not. PLAIN-FILE gets RECORD-1 before COMMIT and RECORD-2 after
      *> it, and is closed; then a fatal condition ends the run unit.
      *> PLAIN.DAT must hold both records. What the rollback does to a
      *> file of the clause is abnormal_termination_rolls_back.
      *> Fails if the rollback at an abnormal termination takes back
      *> the changes of every file of the run unit: PLAIN.DAT then
      *> holds RECORD-1 alone.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABNPLAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ROLL-FILE ASSIGN TO "ROLLED2.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT PLAIN-FILE ASSIGN TO "PLAIN.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON ROLL-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  ROLL-FILE.
       01  ROLL-REC  PIC X(8).
       FD  PLAIN-FILE.
       01  PLAIN-REC PIC X(8).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT ROLL-FILE PLAIN-FILE
           MOVE "RECORD-1" TO ROLL-REC PLAIN-REC
           WRITE ROLL-REC
           WRITE PLAIN-REC
           COMMIT
           MOVE "RECORD-2" TO ROLL-REC PLAIN-REC
           WRITE ROLL-REC
           WRITE PLAIN-REC
           CLOSE PLAIN-FILE
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-RANGE-INDEX
           DISPLAY "NOT TERMINATED"
           STOP RUN.
