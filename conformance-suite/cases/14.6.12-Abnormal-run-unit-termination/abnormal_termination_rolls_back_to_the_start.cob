      *>--- conformance-case
      *> id: abnormal_termination_rolls_back_to_the_start
      *> rules: [GR-14.6.12-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-34, A.4.3]
      *> files: [ROLLST.DAT]
      *> source-format: fixed
      *> output-file: {name: ROLLST.DAT, expected: abnormal_termination_rolls_back_to_the_start.dat}
      *> portable: unverified
      *>---
      *> §2023:14.6.12: "If commit and rollback is in effect, a
      *> rollback is executed. This rollback differs from user
      *> specified rollbacks in that only files and not any of the data
      *> items ... are restored to their values at the point of the
      *> previous commit or, if none, the beginning of execution." The
      *> harness stages ROLLST.DAT with RECORD-1. The program opens it
      *> EXTEND under an APPLY COMMIT clause, writes RECORD-2 and
      *> executes no COMMIT; then a fatal condition ends the run unit.
      *> ROLLST.DAT must hold RECORD-1 alone, as at the beginning of
      *> execution. The arm with a previous COMMIT is
      *> abnormal_termination_rolls_back.
      *> Fails if there is no rollback without a previous COMMIT: the
      *> file then holds RECORD-2 too.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ROLLST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ROLL-FILE ASSIGN TO "ROLLST.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON ROLL-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  ROLL-FILE.
       01  ROLL-REC  PIC X(8).
       PROCEDURE DIVISION.
       M1.
           OPEN EXTEND ROLL-FILE
           MOVE "RECORD-2" TO ROLL-REC
           WRITE ROLL-REC
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-RANGE-INDEX
           DISPLAY "NOT TERMINATED"
           STOP RUN.
