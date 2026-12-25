      *>--- conformance-case
      *> id: c13d-external-name-twice
      *> rules: [SR-13.18.22.3-2, 2014-SR-13.18.22.2-2,
      *>     2002-SR-13.16.20.2-2, 1985-SR-X.4.5.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-external-name-twice-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR2: the externalized name of an EXTERNAL
      *> entry shall not be that of another EXTERNAL entry of the
      *> source element. Without the AS phrase the name is the data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D511.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X EXTERNAL.
<<     01  A PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
