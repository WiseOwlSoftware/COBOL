      *>--- conformance-case
      *> id: cd-entry-section-refusal-control
      *> rules: [2002-SR-A.1.2.2-1, 1985-SR-XIV.2.2.3-1]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of a CD entry in another section of the data
      *> division (§2002:A.1.2.2 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDS.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD CIN FOR INPUT.
       01 R1 PIC X(87).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
