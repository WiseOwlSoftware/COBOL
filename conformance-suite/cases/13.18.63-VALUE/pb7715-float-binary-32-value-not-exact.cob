      *>--- conformance-case
      *> id: pb7715-float-binary-32-value-not-exact
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb7715-float-binary-32-value-not-exact-ok
      *> requires: [A.3-17, A.3-22]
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
      *> The value lies within the range of binary32, so it is refused
      *> for its trailing digits alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7715A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 F USAGE FLOAT-BINARY-32 VALUE 16777217.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
