      *>--- conformance-case
      *> id: c13d-entry-name-qualified
      *> rules: [SR-13.18.20.3-1, 2014-SR-13.18.20.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-entry-name-qualified-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.20.3 SR1: data-name-1 shall not be qualified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D551.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05 A OF G PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
