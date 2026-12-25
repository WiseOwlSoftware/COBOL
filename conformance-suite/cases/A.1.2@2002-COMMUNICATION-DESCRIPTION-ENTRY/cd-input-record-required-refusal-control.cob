      *>--- conformance-case
      *> id: cd-input-record-required-refusal-control
      *> rules: [2002-SR-A.1.2.2-4, 1985-SR-XIV.2.2.3-4]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of a CD entry without clauses and without a
      *> level 01 entry (§2002:A.1.2.2 SR4): the entry follows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDR.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD CIN FOR INPUT.
       01 R1 PIC X(87).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
