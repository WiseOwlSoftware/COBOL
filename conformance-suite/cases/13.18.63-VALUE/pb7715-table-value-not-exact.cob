      *>--- conformance-case
      *> id: pb7715-table-value-not-exact
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR2 / §2023:13.18.63.3 SR2: "The values
      *> specified shall be representable exactly in the subject of the
      *> entry, without truncation of leading or trailing nonzero
      *> digits, except ... b) When the usage of the subject of the
      *> entry is a standard binary floating-point usage and the value
      *> is a noninteger literal".
      *> The same rule for a literal of a format 2 (table) VALUE clause.
      *> The conforming control is pb7715_float_binary_value_exact.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7715D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 F USAGE FLOAT-BINARY-32 OCCURS 2
             VALUES 16777217 FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
