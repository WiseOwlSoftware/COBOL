      *>--- conformance-case
      *> id: c13d-external-pointer
      *> rules: [SR-13.18.22.3-4, 2014-SR-13.18.22.2-4,
      *>     2002-SR-13.16.20.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-external-pointer-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR4: the EXTERNAL clause shall not be
      *> specified for a data item of class object or pointer. P is a
      *> data pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D515.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  P USAGE POINTER EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
