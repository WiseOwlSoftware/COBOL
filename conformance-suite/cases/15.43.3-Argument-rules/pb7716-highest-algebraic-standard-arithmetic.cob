      *>--- conformance-case
      *> id: pb7716-highest-algebraic-standard-arithmetic
      *> rules: [AR-15.43.3-2, 2014-AR-15.39.2-2]
      *> source-format: fixed
      *>---
      *> §2014:15.39.2 AR2: "If standard arithmetic is in effect,
      *> argument-1 shall not be a data item whose data description
      *> entry specifies FLOAT-BINARY-32, FLOAT-BINARY-64,
      *> FLOAT-BINARY-128, FLOAT-DECIMAL-16, or FLOAT-DECIMAL-34."
      *> ARITHMETIC IS STANDARD puts standard arithmetic in effect. The
      *> rule is COBOL-2014's alone: COBOL-2002 has no such usage and
      *> COBOL-2023 has no ARITHMETIC IS STANDARD. The control is
      *> pb7716_algebraic_standard_arithmetic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7716H.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION HIGHEST-ALGEBRAIC (F) NOT = 0
               DISPLAY "ACCEPTED" END-IF
           STOP RUN.
