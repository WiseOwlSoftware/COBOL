      *>--- conformance-case
      *> id: pb5924-end-program-area-b-85
      *> rules: [1985-SR-IV.7.6-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-end-program-area-b-85-control
      *>---
      *> §1985:IV.7.6 p1: "The end program header must start in area A."
      *> The end program header starts at position 12, in area B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDB.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ENDB".
           STOP RUN.
<<         END PROGRAM ENDB.
