      *>--- conformance-case
      *> id: blank-when-zero-on-an-index-item-85
      *> rules: [1985-SR-VI.5.14.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: blank-when-zero-on-an-index-item-85-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.5.14.3 SR6: the BLANK WHEN ZERO clause must not be specified
      *> for a data item whose usage is INDEX.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IX85BLAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X USAGE INDEX BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
