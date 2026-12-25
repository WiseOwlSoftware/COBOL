      *>--- conformance-case
      *> id: c13d-typedef-self-reference
      *> rules: [SR-13.18.58.3-2, 2014-SR-13.18.58.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-typedef-self-reference-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.58.3 SR2: a type declaration shall not contain a
      *> TYPE clause that references itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D542.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
<<         05 A TYPE T.
       01  R PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
