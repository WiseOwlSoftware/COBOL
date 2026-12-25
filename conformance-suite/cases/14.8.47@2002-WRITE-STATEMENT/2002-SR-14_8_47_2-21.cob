      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-21
      *> rules: [2002-SR-14.8.47.2-21, 2014-SR-14.9.47.2-21,
      *>    SR-14.9.51.3-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: write_sequential_lock_phrase_control
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR21 (§2014:14.9.47.2 SR21, §2023:14.9.51.3
      *> SR22): "If automatic locking has been specified for the write
      *> file, neither the WITH LOCK phrase nor the WITH NO LOCK phrase
      *> shall be specified." The write file is sequential, so the
      *> statement is one of format 1: a compiler that asks in its
      *> random format alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "LOCKW.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT OUT-FILE
           MOVE "HELLO" TO OUT-REC
<<         WRITE OUT-REC WITH LOCK
           CLOSE OUT-FILE
           STOP RUN.
