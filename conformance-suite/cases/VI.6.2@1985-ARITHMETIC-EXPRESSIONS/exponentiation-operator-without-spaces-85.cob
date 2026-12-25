      *>--- conformance-case
      *> id: exponentiation-operator-without-spaces-85
      *> rules: [1985-SR-VI.6.2.2-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: exponentiation-operator-without-spaces-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.2: the arithmetic operators "are represented by
      *> specific characters that must be preceded by a space and
      *> followed by a space." The operator ** of two characters has no
      *> space on either side. Fails if the spaces are asked for at the
      *> operators of one character only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPNSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 6.
       01  R PIC 99.
       PROCEDURE DIVISION.
       P1.
<<         COMPUTE R = A**2.
           IF R = 36 DISPLAY "SQUARE" ELSE DISPLAY "OTHER".
           STOP RUN.
