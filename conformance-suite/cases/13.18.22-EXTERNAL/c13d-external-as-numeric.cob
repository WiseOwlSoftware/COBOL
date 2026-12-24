      *>--- conformance-case
      *> id: c13d-external-as-numeric
      *> rules: [SR-13.18.22.3-3, 2014-SR-13.18.22.2-3,
      *>     2002-SR-13.16.20.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-external-as-numeric-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR3: literal-1 of the AS phrase shall be an
      *> alphanumeric or national literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D512.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC X EXTERNAL AS 12.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
