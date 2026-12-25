      *>--- conformance-case
      *> id: dde-picture-on-binary-double
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: dde-picture-on-binary-double-ok
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR8 (§2014:13.16.2 SR8 and §2002:13.14.2 SR8 the
      *> same): the PICTURE clause shall not be specified for an item
      *> whose usage is BINARY-DOUBLE. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7APU20.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC 9(2) USAGE BINARY-DOUBLE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
