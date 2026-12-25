      *>--- conformance-case
      *> id: c13d-entry-name-subscripted
      *> rules: [SR-13.18.20.3-1, 2014-SR-13.18.20.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-entry-name-subscripted-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.20.3 SR1: data-name-1 shall not be subscripted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D552.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05 A (1) PIC X OCCURS 2.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
