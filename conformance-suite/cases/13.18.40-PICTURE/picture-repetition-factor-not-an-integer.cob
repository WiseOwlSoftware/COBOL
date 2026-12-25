      *>--- conformance-case
      *> id: picture-repetition-factor-not-an-integer
      *> rules: [2014-SR-13.18.40.2-6, SR-13.18.40.3-6,
      *>    2014-SR-13.10.2-2, SR-13.10.3-2, 2002-SR-13.9.2-2,
      *>    2002-SR-13.16.38.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: picture-repetition-factor-not-an-integer-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR6 (§2023:13.18.40.3 SR6): "An unsigned
      *> nonzero integer that is enclosed in parentheses indicates the
      *> number of consecutive occurrences" and "The integer may be
      *> specified by a constant-name". The value of the constant is
      *> 1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICREPNI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K15 CONSTANT AS 1.5.
       01  K2 CONSTANT AS 2.
<<     01  A PIC X(K15).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
