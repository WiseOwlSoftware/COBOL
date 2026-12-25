      *>--- conformance-case
      *> id: fd-format-clause-with-fixed-records
      *> rules: [2002-SR-13.3.4.2-5, 2014-SR-13.4.4.2-5, SR-13.4.5.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: fd-format-clause-with-fixed-records-ok
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR6 (§2002:13.3.4.2 SR5): when the FORMAT clause is
      *> specified, variable-length records shall be specified for the file.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDFMTF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fdfmtf.dat".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F FORMAT CHARACTER DATA RECORD CONTAINS 10 CHARACTERS.
       01  R PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
