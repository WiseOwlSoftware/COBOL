      *>--- conformance-case
      *> id: suite23_implicit_commit_at_the_end
      *> rules: [GR-14.6.11-1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> output-file: {name: S23ICE.DAT, expected: suite23_implicit_commit_at_the_end.dat}
      *> source-format: fixed
      *>---
      *> §2023:14.6.11: "An implicit COMMIT statement is executed for
      *> the files specified in all active APPLY COMMIT clauses in the
      *> run unit." RECORD-2 is written after the only COMMIT of the
      *> program. The normal end commits it, so the file holds both
      *> records. If the end rolled the open unit of work back, as an
      *> abnormal end does (§2023:14.6.12), the file would hold
      *> RECORD-1 alone.
      *> ROLL-FILE is the second file of its clause: an end that commits
      *> the first file of a clause alone leaves RECORD-1 too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23ICE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FIRST-FILE ASSIGN TO "S23ICE1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT ROLL-FILE ASSIGN TO "S23ICE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON FIRST-FILE ROLL-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD FIRST-FILE.
       01 FIRST-REC PIC X(8).
       FD ROLL-FILE.
       01 ROLL-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FIRST-FILE ROLL-FILE
           MOVE "RECORD-1" TO FIRST-REC
           WRITE FIRST-REC
           MOVE "RECORD-1" TO ROLL-REC
           WRITE ROLL-REC
           COMMIT
           MOVE "RECORD-2" TO FIRST-REC
           WRITE FIRST-REC
           MOVE "RECORD-2" TO ROLL-REC
           WRITE ROLL-REC
           DISPLAY "STOPPING"
           STOP RUN.
