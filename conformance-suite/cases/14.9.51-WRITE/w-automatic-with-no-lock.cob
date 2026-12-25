      *>--- conformance-case
      *> id: w-automatic-with-no-lock
      *> rules: [SR-14.9.51.3-22, 2014-SR-14.9.47.2-21,
      *>     2002-SR-14.8.47.2-21]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: write-lock-phrase-refusal-control
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.3: "If automatic locking has been specified for
      *> the write file, neither the WITH LOCK phrase nor the WITH NO
      *> LOCK phrase shall be specified." The marked line breaks it:
      *> WITH NO LOCK, and automatic locking is specified for A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C37H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "L1C37HA.dat"
               ORGANIZATION IS RELATIVE
               LOCK MODE IS AUTOMATIC.
           SELECT M ASSIGN TO "L1C37HM.dat"
               ORGANIZATION IS RELATIVE
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD A.
       01 A-REC PIC X(4).
       FD M.
       01 M-REC PIC X(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT M.
           MOVE "AAAA" TO M-REC.
           WRITE M-REC WITH LOCK.
<<         WRITE A-REC WITH NO LOCK.
           CLOSE M.
           DISPLAY "OK".
           STOP RUN.
