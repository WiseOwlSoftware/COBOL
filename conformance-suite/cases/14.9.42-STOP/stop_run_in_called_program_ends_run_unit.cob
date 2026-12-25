      *>--- conformance-case
      *> id: stop_run_in_called_program_ends_run_unit
      *> rules: [GR-14.9.42.4-1, 2002-GR-14.8.38.3-1,
      *>    2014-GR-14.9.38.3-1, GR-14.9.42.4-6, 2002-GR-14.8.38.3-6,
      *>    2014-GR-14.9.38.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.38.3 GR1: "The operations described in 14.6.10,
      *> Normal run unit termination, are performed." The first of them
      *> is an implicit CLOSE of each open file, and "Any declaratives
      *> associated with these files are not executed" (§2014:14.6.10).
      *>
      *> The called program opens a file, writes to it and executes
      *> STOP RUN while its caller is active with an open file of its
      *> own. The run unit ends there: neither the statement after the
      *> PERFORM, nor the caller's statement after CALL, nor either
      *> file's USE procedure displays its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FM ASSIGN TO "c14e08m.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  FM.
       01  M-REC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-M SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FM.
       USE-M-P.
           DISPLAY "USE PROCEDURE OF FM".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT FM.
           MOVE "MAIN" TO M-REC.
           WRITE M-REC.
           DISPLAY "BEFORE CALL".
           CALL "C14E08S".
           DISPLAY "AFTER CALL".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E08S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "c14e08s.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  FS.
       01  S-REC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-S SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FS.
       USE-S-P.
           DISPLAY "USE PROCEDURE OF FS".
       END DECLARATIVES.
       SUB-S SECTION.
       SUB-P.
           OPEN OUTPUT FS.
           MOVE "SUBP" TO S-REC.
           WRITE S-REC.
           DISPLAY "BEFORE STOP".
           PERFORM ENDING.
           DISPLAY "AFTER PERFORM".
           EXIT PROGRAM.
       ENDING.
           STOP RUN.
       END PROGRAM C14E08S.
       END PROGRAM C14E08.
