      *>--- conformance-case
      *> id: c13d-external-as-zero-length
      *> rules: [SR-13.18.22.3-3, 2014-SR-13.18.22.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-external-as-zero-length-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR3: literal-1 of the AS phrase shall not be
      *> a zero-length literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D514.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC X EXTERNAL AS "".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
