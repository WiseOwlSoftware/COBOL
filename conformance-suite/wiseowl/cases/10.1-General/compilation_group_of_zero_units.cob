      *>--- conformance-case
      *> id: compilation_group_of_zero_units
      *> rules: [GR-10.1-p1]
      *> accept: {from: 2023}
      *> files: [zerounit.cbl]
      *> build: ["zerounit.cbl > ZEROUNIT", "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:10.1: a structured compilation group consists of zero,
      *> one, or more compilation units. The build step compiles
      *> zerounit.cbl, whose group holds no compilation unit after text
      *> manipulation (its only program is in a false >>IF branch). A
      *> compiler that requires at least one unit refuses that step and
      *> the case fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZUMAIN3.
       PROCEDURE DIVISION.
           DISPLAY "ZERO UNITS ACCEPTED"
           STOP RUN.
