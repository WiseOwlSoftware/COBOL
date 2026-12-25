      *>--- conformance-case
      *> id: pb5924-logop-space-required-85
      *> rules: [1985-SR-VI.6.3.2-p3]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-logop-space-required-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.2: "The logical operators must be preceded by a
      *> space and followed by a space."
      *> No space stands beside AND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGOPNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
<<         IF (A = 1)AND(B = 2) DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
