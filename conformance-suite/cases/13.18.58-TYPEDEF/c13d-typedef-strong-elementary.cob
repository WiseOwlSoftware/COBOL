      *>--- conformance-case
      *> id: c13d-typedef-strong-elementary
      *> rules: [SR-13.18.58.3-1, 2014-SR-13.18.58.2-1,
      *>     2002-SR-13.16.56.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-typedef-strong-elementary-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.58.3 SR1: if the subject of the entry is an
      *> elementary item, the STRONG phrase shall not be specified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D541.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  T TYPEDEF STRONG PIC X.
       01  R TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
