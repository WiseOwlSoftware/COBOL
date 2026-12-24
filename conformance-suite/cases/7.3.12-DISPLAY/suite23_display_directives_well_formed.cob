      *>--- conformance-case
      *> id: suite23_display_directives_well_formed
      *> rules: [SR-7.3.12.3-1, SR-7.3.3-1, SR-7.3.12.3-2, SR-7.3.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.12.3 SR1 and SR2: each directive is on one line, and
      *> the arithmetic expressions are formed by §2023:7.3.6.
      *> The control of 4 flagged tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23DISPL.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DISPLAY "AAAA" "BBB"
       >>DISPLAY 2 * 3
       >>DISPLAY 1 + 1
           DISPLAY "DONE"
           STOP RUN.
