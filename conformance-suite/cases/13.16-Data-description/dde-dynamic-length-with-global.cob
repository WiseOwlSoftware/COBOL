      *>--- conformance-case
      *> id: dde-dynamic-length-with-global
      *> rules: [2014-SR-13.16.2-18, SR-13.16.3-18]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: dde-dynamic-length-with-global-ok
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR18 (§2014:13.16.2 SR18): with the DYNAMIC LENGTH
      *> clause the only other clauses permitted are those listed; GLOBAL is
      *> not one. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEDLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC X DYNAMIC LENGTH IS GLOBAL.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
