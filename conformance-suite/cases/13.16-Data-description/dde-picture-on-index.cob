      *>--- conformance-case
      *> id: dde-picture-on-index
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8,
      *>    1985-SR-VI.5.14.3-6, 1985-SR-VI.5.3.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: dde-picture-on-index-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR8: the PICTURE clause shall not be specified for an
      *> item whose usage is INDEX.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEPICIND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC 9(4) USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
