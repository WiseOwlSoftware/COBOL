      *>--- conformance-case
      *> id: cd-entry-in-local-storage
      *> rules: [2002-SR-A.1.2.2-1, 1985-SR-XIV.2.2.3-1]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: cd-entry-section-refusal-control
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR1: "A CD entry shall appear only in the
      *> communication section." The marked CD entry stands in the
      *> local-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDS3.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
<<     CD CIN FOR INPUT.
       01 R1 PIC X(87).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
