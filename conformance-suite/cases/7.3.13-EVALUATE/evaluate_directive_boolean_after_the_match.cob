      *>--- conformance-case
      *> id: evaluate_directive_boolean_after_the_match
      *> rules: [SR-7.3.13.3-15, 2014-SR-7.3.10.2-15,
      *>    2002-SR-7.2.10.2-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1364-when-after-match-boolean-formation: the
      *> same program with a boolean literal in place of the numeric
      *> one in the second WHEN phrase (§2023:7.3.13.3 SR15). The first
      *> phrase is true, so its text alone is selected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1364N08C.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE B"1"
       >>WHEN B"1"
           DISPLAY "FIRST"
       >>WHEN B"1" B-AND B"0"
           DISPLAY "SECOND"
       >>END-EVALUATE
           STOP RUN.
