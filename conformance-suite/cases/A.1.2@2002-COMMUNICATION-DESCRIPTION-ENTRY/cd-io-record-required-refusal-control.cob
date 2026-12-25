      *>--- conformance-case
      *> id: cd-io-record-required-refusal-control
      *> rules: [2002-SR-A.1.2.2-4, 1985-SR-XIV.2.2.3-4, 1985-FMT-XIV.2.2.2]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of a CD entry without clauses and without a
      *> level 01 entry (§2002:A.1.2.2 SR4): the entry follows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDQ.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD CIO FOR I-O.
       01 R1 PIC X(33).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
