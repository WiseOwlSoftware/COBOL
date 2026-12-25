      *>--- conformance-case
      *> id: rewrite-from-own-record-relative
      *> rules: [1985-SR-VIII.4.6.3-1]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: rewrite-from-own-record-relative-control
      *>---
      *> §1985:VIII.4.6.3 SR1: not the same storage area.
      *> R2 is the second record description entry of the file, so it
      *> has the storage area of the first under another name. A
      *> compiler that compares the names alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSAMR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwsamr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN I-O F.
<<         REWRITE R FROM R2.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
