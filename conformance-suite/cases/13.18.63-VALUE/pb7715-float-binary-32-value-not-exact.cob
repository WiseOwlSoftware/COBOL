      *>--- conformance-case
      *> id: pb7715-float-binary-32-value-not-exact
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR2 / §2023:13.18.63.3 SR2: "The values
      *> specified shall be representable exactly in the subject of the
      *> entry, without truncation of leading or trailing nonzero
      *> digits, except ... b) When the usage of the subject of the
      *> entry is a standard binary floating-point usage and the value
      *> is a noninteger literal".
      *> 16777217 is 2**24 + 1: 25 significant bits, and binary32 holds
      *> 24. It is an integer literal, so exception b) does not apply.
      *> The conforming control is pb7715_float_binary_value_exact.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7715A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-32 VALUE 16777217.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
