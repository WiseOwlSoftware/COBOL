      *>--- conformance-case
      *> id: cd-initial-two-inputs-refusal-control
      *> rules: [2002-SR-A.1.2.2-2, 1985-SR-XIV.2.2.3-2]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of INITIAL in two CD entries (§2002:A.1.2.2
      *> SR2): one specifies it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDJ.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD CIN FOR INITIAL INPUT.
       01 R1 PIC X(87).
<<     CD C2 FOR INPUT.
       01 R2 PIC X(87).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
