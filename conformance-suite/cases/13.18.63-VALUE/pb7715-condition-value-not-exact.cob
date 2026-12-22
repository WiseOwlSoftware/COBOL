      *>--- conformance-case
      *> id: pb7715-condition-value-not-exact
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR2 / §2023:13.18.63.3 SR2: "The values
      *> specified shall be representable exactly in the subject of the
      *> entry, without truncation of leading or trailing nonzero
      *> digits, except ... b) When the usage of the subject of the
      *> entry is a standard binary floating-point usage and the value
      *> is a noninteger literal".
      *> The rule opens ALL FORMATS and speaks of "all literals in the
      *> VALUE clause": a condition-name's value is one, and the subject
      *> is its conditional variable. No value of F could equal
      *> 16777217. The conforming control is
      *> pb7715_float_binary_value_exact.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7715C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-32.
          88 F1 VALUE 5 16777217.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
