      *>--- conformance-case
      *> id: suite23_implicit_commit_of_two_programs
      *> rules: [GR-14.6.11-1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> output-file: {name: S23IC2B.DAT,
      *>    expected: suite23_implicit_commit_of_two_programs.dat}
      *> source-format: fixed
      *>---
      *> §2023:14.6.11: "An implicit COMMIT statement is executed for the
      *> files specified in all active APPLY COMMIT clauses in the run
      *> unit." Two programs have the clause, each for a file of its own;
      *> both have been activated, so both clauses are active
      *> (§2023:12.4.6.3.4 GR5). Each writes RECORD-1, the called program
      *> commits, and each writes RECORD-2 before the normal end.
      *> The file of the called program is compared: it holds both
      *> records. suite23_implicit_commit_at_the_end compares the one of
      *> a main program.
      *> Fails if the end commits the files of the program that executes
      *> STOP RUN alone: the file would hold RECORD-1 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23IC2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MAIN-FILE ASSIGN TO "S23IC2A.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON MAIN-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD MAIN-FILE.
       01 MAIN-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT MAIN-FILE
           MOVE "RECORD-1" TO MAIN-REC
           WRITE MAIN-REC
           CALL "S23IC2C"
           MOVE "RECORD-2" TO MAIN-REC
           WRITE MAIN-REC
           DISPLAY "STOPPING"
           STOP RUN.
       END PROGRAM S23IC2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23IC2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CALLED-FILE ASSIGN TO "S23IC2B.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON CALLED-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD CALLED-FILE.
       01 CALLED-REC PIC X(8).
       PROCEDURE DIVISION.
       CALLED-P.
           OPEN OUTPUT CALLED-FILE
           MOVE "RECORD-1" TO CALLED-REC
           WRITE CALLED-REC
           COMMIT
           MOVE "RECORD-2" TO CALLED-REC
           WRITE CALLED-REC
           GOBACK.
       END PROGRAM S23IC2C.
