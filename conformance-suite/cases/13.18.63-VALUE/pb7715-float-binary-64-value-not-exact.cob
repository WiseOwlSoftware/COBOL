      *>--- conformance-case
      *> id: pb7715-float-binary-64-value-not-exact
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR2 / §2023:13.18.63.3 SR2: "The values
      *> specified shall be representable exactly in the subject of the
      *> entry, without truncation of leading or trailing nonzero
      *> digits, except ... b) When the usage of the subject of the
      *> entry is a standard binary floating-point usage and the value
      *> is a noninteger literal".
      *> 9007199254740993 is 2**53 + 1: 54 significant bits, and
      *> binary64 holds 53. The literal is an integer literal.
      *> The conforming control is pb7715_float_binary_value_exact.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7715B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-64 VALUE 9007199254740993.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
