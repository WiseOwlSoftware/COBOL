      *>--- conformance-case
      *> id: dde-picture-on-float-extended
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: dde-picture-on-float-extended-ok
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR8 (§2014:13.16.2 SR8 and §2002:13.14.2 SR8 the
      *> same): the PICTURE clause shall not be specified for an item
      *> whose usage is FLOAT-EXTENDED. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7APU40.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC 9(2) USAGE FLOAT-EXTENDED.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
