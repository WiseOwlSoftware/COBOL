      *>--- conformance-case
      *> id: c13d-external-strong-group
      *> rules: [2014-SR-13.18.22.2-4, 2002-SR-13.16.20.2-4]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: c13d-external-strong-group-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.22.2 SR4: the EXTERNAL clause shall not be
      *> specified for a strongly-typed group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D517.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05 X PIC X.
<<     01  R TYPE T EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
