      *>--- conformance-case
      *> id: pb7715_float_binary_value_exact
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2014-GR-14.6.8.1-1]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-22]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR2 / §2023:13.18.63.3 SR2: "The values
      *> specified shall be representable exactly in the subject of the
      *> entry, without truncation of leading or trailing nonzero
      *> digits, except ... b) When the usage of the subject of the
      *> entry is a standard binary floating-point usage and the value
      *> is a noninteger literal".
      *> The values the rule admits. A: 2**24, B: -(2**25), C: 2**53 +
      *> 2,
      *> D: 2**24 + 2 needs 24 bits; each is held exactly, so each comes
      *> back whole. The significant bits are counted without the
      *> trailing zero bits: a check of the magnitude alone fails B, C.
      *> N, X: exception b). "An integer literal is a fixed-point
      *> numeric literal that contains no decimal point"
      *> (§2014:8.3.1.2.2.1, §2023:8.3.3.3.2), so 16777217.0 and
      *> 1.6777217E+7 are noninteger literals and may be rounded to a
      *> neighbour.
      *> S: FLOAT-SHORT is exception a), the implementor's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7715V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE FLOAT-BINARY-32 VALUE 16777216.
       01 B USAGE FLOAT-BINARY-32 VALUE -33554432.
          88 B1 VALUE 7 -33554432.
       01 C USAGE FLOAT-BINARY-64 VALUE 9007199254740994.
       01 T.
          05 D USAGE FLOAT-BINARY-32 OCCURS 2
             VALUES 16777218 FROM (1) TO (2).
       01 N USAGE FLOAT-BINARY-32 VALUE 16777217.0.
       01 X USAGE FLOAT-BINARY-32 VALUE 1.6777217E+7.
       01 S USAGE FLOAT-SHORT VALUE 16777217.
       01 E PIC -9(16).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE A TO E DISPLAY "A " E
           MOVE B TO E DISPLAY "B " E
           MOVE C TO E DISPLAY "C " E
           MOVE D (2) TO E DISPLAY "D " E
           IF B1 DISPLAY "B1 TRUE" END-IF
           IF N NOT < 16777216 AND N NOT > 16777218
               DISPLAY "N NEAR" END-IF
           IF X NOT < 16777216 AND X NOT > 16777218
               DISPLAY "X NEAR" END-IF
           IF S > 0 DISPLAY "S SET" END-IF
           STOP RUN.
