      *>--- conformance-case
      *> id: pb5924-arith-op-unspaced-85
      *> rules: [1985-SR-VI.6.2.2-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-arith-op-unspaced-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.2: the arithmetic operators "are represented by
      *> specific characters that must be preceded by a space and
      *> followed by a space."
      *> The binary plus sign has no space on either side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       P1.
<<         COMPUTE N = N+1.
           IF N = 8 DISPLAY "EIGHT" ELSE DISPLAY "NOT EIGHT".
           STOP RUN.
