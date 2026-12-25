      *>--- conformance-case
      *> id: justified-on-a-numeric-item
      *> rules: [2002-SR-13.16.30.2-3, 2014-SR-13.18.32.2-3,
      *>    SR-13.18.32.3-3, 1985-SR-VI.5.6.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: justified-on-a-numeric-item-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.32.3 SR3: the JUSTIFIED clause may be specified only for
      *> category alphabetic, alphanumeric, boolean, or national, not numeric.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC 9(3) JUSTIFIED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
