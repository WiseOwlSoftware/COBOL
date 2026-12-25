      *>--- conformance-case
      *> id: read-into-own-record-indexed
      *> rules: [1985-SR-IX.4.5.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: read-into-own-record-indexed-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSAMI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdsami.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
<<         READ F INTO R AT END CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
