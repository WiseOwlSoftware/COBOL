      *>--- conformance-case
      *> id: suite23_push_all_and_pop_all_between_statements
      *> rules: [SR-7.3.22.3-3, SR-7.3.20.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.3 SR3 and §2023:7.3.20.3 SR3: the two directives
      *> with ALL stand between statements in the procedure division.
      *> The control of the tests with one of them inside a statement or
      *> outside the compilation unit.
      *> Fails if a directive is refused there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPALL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A"
       >>PUSH ALL
           DISPLAY "B"
       >>POP ALL
           DISPLAY "C"
           STOP RUN.
       END PROGRAM PPALL.
