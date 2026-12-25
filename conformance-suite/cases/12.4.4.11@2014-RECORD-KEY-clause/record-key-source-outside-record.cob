      *>--- conformance-case
      *> id: record-key-source-outside-record
      *> rules: [2002-SR-12.3.4.12.2-2, 2014-SR-12.4.4.11.2-2,
      *>    SR-12.4.5.12.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb743-record-key-mixed-categories-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.12.3 SR2 (§2014:12.4.4.11.2 SR2 and
      *> §2002:12.3.4.12.2 SR2 the same): data-name-2 shall be of
      *> category alphanumeric or national "within a record description
      *> entry associated with the file-name". The second item of SOURCE
      *> is in the working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKSOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RKSOUT.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
<<             RECORD KEY IS PK SOURCE IS K1 W
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K1 PIC X(3).
           05 K2 PIC N(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
