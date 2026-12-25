      *>--- conformance-case
      *> id: stop-run-closes-the-file-of-the-caller-85
      *> rules: [1985-GR-VI.6.24.4-2]
      *> accept: [85]
      *> output-file: {name: P85STEB1.DAT,
      *>    expected: stop-run-closes-the-file-of-the-caller-85.exp}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.24.4 GR2: "During the execution of a STOP RUN
      *> statement, an implicit CLOSE statement without any optional
      *> phrases is executed for each file that is in the open mode in
      *> the run unit." The file compared is that of the calling
      *> program; the called program has opened a file of its own when
      *> it executes STOP RUN. Fails if only the files of the program
      *> that executes the statement are closed. The external form is
      *> that of stop-run-closes-each-open-file-85: 8 bytes a record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85STEB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "P85STEB1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(8).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT FA.
           MOVE "CALLER-1" TO RA.
           WRITE RA.
           MOVE "CALLER-2" TO RA.
           WRITE RA.
           CALL "P85STEBS".
           DISPLAY "NOT REACHED".
           STOP RUN.
       END PROGRAM P85STEB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85STEBS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "P85STEB2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FB.
       01  RB PIC X(8).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT FB.
           MOVE "CALLED-1" TO RB.
           WRITE RB.
           DISPLAY "BEFORE STOP RUN".
           STOP RUN.
       END PROGRAM P85STEBS.
