      *>--- conformance-case
      *> id: stop-run-closes-each-open-file-85
      *> rules: [1985-GR-VI.6.24.4-2]
      *> accept: [85]
      *> output-file: {name: P85STEA2.DAT,
      *>    expected: stop-run-closes-each-open-file-85.exp}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.24.4 GR2: "During the execution of a STOP RUN
      *> statement, an implicit CLOSE statement without any optional
      *> phrases is executed for each file that is in the open mode in
      *> the run unit."
      *> Three files are open. The file compared is the one opened,
      *> written and described between the two others, so a STOP RUN
      *> that closes only the first or only the last file leaves it
      *> without its two records. The external form is that of g85_z07:
      *> 8 bytes a record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85STEA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "P85STEA1.DAT".
           SELECT FB ASSIGN TO "P85STEA2.DAT".
           SELECT FC ASSIGN TO "P85STEA3.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(8).
       FD  FB.
       01  RB PIC X(8).
       FD  FC.
       01  RC PIC X(8).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT FA.
           OPEN OUTPUT FB.
           OPEN OUTPUT FC.
           MOVE "FIRST--1" TO RA.
           WRITE RA.
           MOVE "MIDDLE-1" TO RB.
           WRITE RB.
           MOVE "MIDDLE-2" TO RB.
           WRITE RB.
           MOVE "LAST---1" TO RC.
           WRITE RC.
           DISPLAY "BEFORE STOP RUN".
           STOP RUN.
