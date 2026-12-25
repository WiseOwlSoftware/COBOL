      *>--- conformance-case
      *> id: cd-output-record-required-refusal-control
      *> rules: [2002-SR-A.1.2.2-8, 1985-SR-XIV.2.2.3-8,
      *>    2002-SR-A.1.2.2-1, 1985-SR-XIV.2.2.3-1]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of a CD entry without clauses and without a
      *> level 01 entry (§2002:A.1.2.2 SR8): the entry follows.
      *> It is also the control of cd-output-entry-in-working-storage
      *> (SR1): the CD entry stands in the communication section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDO.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD COUT FOR OUTPUT.
       01 R1 PIC X(23).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
