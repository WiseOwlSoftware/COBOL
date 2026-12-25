      *>--- conformance-case
      *> id: justified-on-an-index-item-85
      *> rules: [1985-SR-VI.5.14.3-6, 1985-SR-VI.5.6.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: justified-on-an-index-item-85-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.5.14.3 SR6: the JUSTIFIED RIGHT clause must not be specified
      *> for a data item whose usage is INDEX.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IX85JUST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X USAGE INDEX JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
