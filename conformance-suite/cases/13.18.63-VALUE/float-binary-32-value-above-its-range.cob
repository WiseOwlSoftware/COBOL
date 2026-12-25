      *>--- conformance-case
      *> id: float-binary-32-value-above-its-range
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: float-binary-32-value-near-its-largest
      *> requires: [A.3-17, A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR2 (§2014:13.18.63.2 SR2): the literals
      *> "shall be permissible values within the range indicated by the
      *> PICTURE clause or the USAGE clause". F has no PICTURE clause,
      *> and FLOAT-BINARY-32 is the format binary32, whose largest
      *> value is about 3.4 times 10 to the power 38. The literal is
      *> not an integer literal: item b) lets it lose trailing digits,
      *> not leave the range. Fails if the range is taken from a
      *> PICTURE clause alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FB32RNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  F USAGE FLOAT-BINARY-32 VALUE 1.0E+39.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
