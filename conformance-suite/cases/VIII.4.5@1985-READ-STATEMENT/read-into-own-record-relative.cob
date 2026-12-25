      *>--- conformance-case
      *> id: read-into-own-record-relative
      *> rules: [1985-SR-VIII.4.5.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: read-into-own-record-relative-control
      *>---
      *> §1985:VIII.4.5.3 SR1: not the same storage area.
      *> R2 is the second record description entry of the file, so it
      *> has the storage area of the first under another name. A
      *> compiler that compares the names alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSAMR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdsamr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
<<         READ F INTO R2 AT END CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
