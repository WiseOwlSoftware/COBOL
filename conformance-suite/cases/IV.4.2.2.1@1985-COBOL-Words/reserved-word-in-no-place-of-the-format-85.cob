      *>--- conformance-case
      *> id: reserved-word-in-no-place-of-the-format-85
      *> rules: [1985-SR-IV.4.2.2.1.3-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: reserved-word-in-no-place-of-the-format-85-control
      *>---
      *> §1985:IV.4.2.2.1.3: "Reserved words can only be used as
      *> specified in the general formats." The general format of the
      *> DISPLAY statement does not hold the reserved word SECTION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVPLACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY "A" SECTION.
           STOP RUN.
