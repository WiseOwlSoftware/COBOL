      *>--- conformance-case
      *> id: abnormal_termination_rolls_back_a_called_programs_file
      *> rules: [GR-9.1.18.5-p1, GR-14.6.12-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> output-file: {name: ABNTWOB.DAT, expected:
      *>    abnormal_termination_rolls_back_a_called_programs_file.dat}
      *> source-format: fixed
      *>---
      *> §2023:9.1.18.5: "When a run unit terminates abnormally, all
      *> file changes made since the previous commit or, if none, the
      *> beginning of the run unit are rolled back for all files for
      *> which there are active APPLY COMMIT clauses."
      *> Two programs have the clause, each for a file of its own; both
      *> have been activated, so both clauses are active. The called
      *> program writes RECORD-1, commits and writes RECORD-2. The main
      *> program then ends the run unit with a fatal condition. The file
      *> of the called program is compared: it holds RECORD-1 alone.
      *> Fails if the rollback covers only the files in the clause of
      *> the program that terminates: the file then holds RECORD-2 too.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABNTWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MAIN-FILE ASSIGN TO "ABNTWOA.DAT"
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
           CALL "ABNTWOC"
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-RANGE-INDEX
           DISPLAY "NOT TERMINATED"
           STOP RUN.
       END PROGRAM ABNTWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABNTWOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CALLED-FILE ASSIGN TO "ABNTWOB.DAT"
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
       END PROGRAM ABNTWOC.
