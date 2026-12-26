      *>--- conformance-case
      *> id: abnormal_termination_rolls_back
      *> rules: [GR-14.6.12-p2, GR-9.1.18.5-p1, GR-9.1.18.3-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> output-file: {name: ROLLED.DAT, expected: abnormal_termination_rolls_back.dat}
      *>---
      *> §2023:14.6.12: "If commit and rollback is in effect, a
      *> rollback is executed. This rollback differs from user
      *> specified rollbacks in that only files and not any of the data
      *> items ... are restored to their values at the point of the
      *> previous commit". The file is subject to an APPLY COMMIT
      *> clause. RECORD-1 is written before a COMMIT, RECORD-2 before a
      *> second COMMIT and RECORD-3 after it; then a fatal condition
      *> ends the run unit, and ROLLED.DAT must hold RECORD-1 and
      *> RECORD-2 alone. That the data items are not restored
      *> cannot be shown by the program: no statement is executed after
      *> the rollback.
      *> Fails if no rollback takes place: the file then holds
      *> RECORD-3. Fails too if it goes back to the first COMMIT: the
      *> file then lacks RECORD-2.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABNROLL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ROLL-FILE ASSIGN TO "ROLLED.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON ROLL-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  ROLL-FILE.
       01  ROLL-REC  PIC X(8).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT ROLL-FILE
           MOVE "RECORD-1" TO ROLL-REC
           WRITE ROLL-REC
           COMMIT
           MOVE "RECORD-2" TO ROLL-REC
           WRITE ROLL-REC
           COMMIT
           MOVE "RECORD-3" TO ROLL-REC
           WRITE ROLL-REC
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-RANGE-INDEX
           DISPLAY "NOT TERMINATED"
           STOP RUN.
