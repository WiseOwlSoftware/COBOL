      *>--- conformance-case
      *> id: c13d-external-record-type-not-external
      *> rules: [SR-13.18.22.3-5]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13d-external-record-type-not-external-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR5: when a record description is external,
      *> a strongly-typed type declaration it uses shall also be
      *> external. T is strongly typed and not external; R is
      *> external.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D518.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05 X PIC X.
<<     01  R TYPE T EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
