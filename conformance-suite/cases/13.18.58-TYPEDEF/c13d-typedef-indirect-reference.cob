      *>--- conformance-case
      *> id: c13d-typedef-indirect-reference
      *> rules: [SR-13.18.58.3-2, 2014-SR-13.18.58.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-typedef-indirect-reference-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.58.3 SR2: a type declaration shall not contain a
      *> TYPE clause that indirectly references itself. T refers to U
      *> and U back to T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D543.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05 A TYPE U.
       01  U TYPEDEF.
<<         05 B TYPE T.
       01  R PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
