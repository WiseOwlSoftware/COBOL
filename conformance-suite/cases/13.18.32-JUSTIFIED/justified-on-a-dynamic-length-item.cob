      *>--- conformance-case
      *> id: justified-on-a-dynamic-length-item
      *> rules: [2014-SR-13.18.32.2-4, SR-13.18.32.3-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: justified-on-a-dynamic-length-item-ok
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.32.3 SR4 (§2014:13.18.32.2 SR4): the JUSTIFIED clause shall
      *> not be specified for a dynamic-length elementary item.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTDYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC X DYNAMIC LENGTH LIMIT 10 JUSTIFIED.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
