      *>--- conformance-case
      *> id: suite23_push_and_pop_of_named_directives
      *> rules: [SR-7.3.20.3-1, SR-7.3.22.3-1, SR-7.3.20.3-2,
      *>    SR-7.3.22.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.3 SR1 and SR2, §2023:7.3.22.3 SR1 and SR2: LISTING
      *> may be named within a compilation unit, PROPAGATE outside one.
      *> The control of 12 flagged tests.
       >>PUSH PROPAGATE
       >>POP PROPAGATE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PPN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A"
       >>PUSH LISTING
       >>POP LISTING
           DISPLAY "B"
           STOP RUN.
