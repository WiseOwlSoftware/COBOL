      *>--- conformance-case
      *> id: c13d-external-as-figurative
      *> rules: [SR-13.18.22.3-3, 2014-SR-13.18.22.2-3,
      *>     2002-SR-13.16.20.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-external-as-figurative-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR3: literal-1 of the AS phrase shall not be
      *> a figurative constant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D513.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC X EXTERNAL AS SPACE.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
